import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { test, type TestContext } from 'node:test';
import { fileURLToPath } from 'node:url';

const pdf = fileURLToPath(new URL('../resources/pdf1.pdf', import.meta.url));

function runPdftoppm(args: string[], env: NodeJS.ProcessEnv = process.env) {
  const binaries = process.env.VENDOR_BIN_DIR;
  assert.ok(binaries, 'VENDOR_BIN_DIR must point to the installed bundle');
  const result = spawnSync(path.join(binaries, 'pdftoppm'), args, {
    encoding: 'utf8',
    env,
    timeout: 30_000,
    maxBuffer: 8 * 1024 * 1024,
  });
  assert.ifError(result.error);
  return result;
}

function outputDirectory(t: TestContext): string {
  const directory = mkdtempSync(path.join(tmpdir(), 'pdftoppm test '));
  t.after(() => rmSync(directory, { recursive: true, force: true }));
  return directory;
}

/** Reads the frame size of a baseline or progressive JPEG. */
function jpegSize(bytes: Buffer): { width: number; height: number } {
  assert.deepEqual([...bytes.subarray(0, 3)], [0xff, 0xd8, 0xff], 'Expected a JPEG signature');
  let offset = 2;
  while (offset + 9 < bytes.length) {
    assert.equal(bytes[offset], 0xff, 'Malformed JPEG marker');
    const marker = bytes[offset + 1];
    if (marker === 0xc0 || marker === 0xc2) {
      return { height: bytes.readUInt16BE(offset + 5), width: bytes.readUInt16BE(offset + 7) };
    }
    offset += 2 + bytes.readUInt16BE(offset + 2);
  }
  throw new Error('JPEG frame header not found');
}

/** Share of dark pixels in a binary PPM image. */
function inkRatio(image: Buffer): number {
  const header = /^P6\s+(\d+)\s+(\d+)\s+255\s/.exec(image.subarray(0, 32).toString('latin1'));
  assert.ok(header, 'Expected a binary PPM header');
  const pixels = image.subarray(header[0].length);
  assert.equal(pixels.length, Number(header[1]) * Number(header[2]) * 3);
  let inked = 0;
  for (let index = 0; index < pixels.length; index += 3) {
    if (pixels[index] + pixels[index + 1] + pixels[index + 2] < 600) inked += 1;
  }
  return inked / (pixels.length / 3);
}

/** One page of text in a base-14 font that is not embedded, as Office converters write it. */
function textPdf(): Buffer {
  const content = 'BT /F1 72 Tf 40 300 Td (Hello) Tj 0 -100 Td (World) Tj ET';
  const objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 400 400] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>',
    `<< /Length ${content.length} >>\nstream\n${content}\nendstream`,
  ];
  let body = '%PDF-1.4\n';
  const offsets = objects.map((object, index) => {
    const offset = body.length;
    body += `${index + 1} 0 obj\n${object}\nendobj\n`;
    return offset;
  });
  const xref = body.length;
  body += `xref\n0 ${objects.length + 1}\n0000000000 65535 f \n`;
  body += offsets.map((offset) => `${String(offset).padStart(10, '0')} 00000 n \n`).join('');
  body += `trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
  return Buffer.from(body, 'latin1');
}

test('pdftoppm reports its bundled Poppler version', () => {
  const result = runPdftoppm(['-v']);
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stderr, /^pdftoppm version 26\.12\.0\b/);
});

test('pdftoppm renders only the first page as a JPEG of the requested width', (t) => {
  const prefix = path.join(outputDirectory(t), 'first page');
  const result = runPdftoppm(['-f', '1', '-l', '1', '-singlefile', '-scale-to-x', '1200', '-scale-to-y', '-1', '-jpeg', pdf, prefix]);
  assert.equal(result.status, 0, result.stderr);

  const image = readFileSync(`${prefix}.jpg`);
  const { width, height } = jpegSize(image);
  assert.equal(width, 1200);
  assert.ok(height > width, `Expected a portrait page, got ${width}x${height}`);
  assert.ok(image.length > 10_000, 'Expected rendered page content, not an empty image');
});

test('pdftoppm draws the page content', (t) => {
  const prefix = path.join(outputDirectory(t), 'pixels');
  const result = runPdftoppm(['-f', '1', '-l', '1', '-singlefile', '-r', '30', pdf, prefix]);
  assert.equal(result.status, 0, result.stderr);

  assert.ok(inkRatio(readFileSync(`${prefix}.ppm`)) > 0.01, 'Expected text and graphics on the first page');
});

test('pdftoppm draws non-embedded fonts with its bundled fonts, without any environment', (t) => {
  const directory = outputDirectory(t);
  const source = path.join(directory, 'text.pdf');
  writeFileSync(source, textPdf());
  const prefix = path.join(directory, 'text');
  const result = runPdftoppm(['-singlefile', '-r', '72', source, prefix], {});
  assert.equal(result.status, 0, result.stderr);
  assert.doesNotMatch(result.stderr, /Cannot load/, 'Expected the bundled font configuration');

  assert.ok(inkRatio(readFileSync(`${prefix}.ppm`)) > 0.03, 'Expected the text to be drawn');
});

test('pdftoppm rejects a corrupted PDF without producing an image', (t) => {
  const directory = outputDirectory(t);
  const corrupted = path.join(directory, 'corrupted.pdf');
  writeFileSync(corrupted, readFileSync(pdf).subarray(0, 512));
  const prefix = path.join(directory, 'corrupted');
  const result = runPdftoppm(['-f', '1', '-l', '1', '-singlefile', '-jpeg', corrupted, prefix]);

  assert.notEqual(result.status, 0);
  assert.throws(() => readFileSync(`${prefix}.jpg`), { code: 'ENOENT' });
});
