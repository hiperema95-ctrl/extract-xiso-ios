/**
 * Xbox 360 USB / Games on Demand (SVOD) -> Trimmed XISO (.iso) Converter
 *
 * Reads Xbox 360 USB drive Content/0000000000000000/<TitleID>/00007000|00004000|00005000
 * packages (STFS LIVE/PIRS/CON header + .data/Data0000..DataNNNN chunks),
 * strips interleaved SVOD Level-1 (0x1000) & Level-0 (0x1000 per 0xCD000) Merkle hash tables,
 * aligns MICROSOFT*XBOX*MEDIA to Sector 32 (0x10000), and outputs a valid trimmed XISO.
 */

import { SECTOR_SIZE } from './xdvdfs';

const XDVDFS_MAGIC = 'MICROSOFT*XBOX*MEDIA';
const SVOD_HASH_SIZE = 0x1000; // 4,096 bytes
const SVOD_BLOCKS_PER_L0 = 204; // 0xCC blocks
const SVOD_L0_DATA_SIZE = SVOD_BLOCKS_PER_L0 * 0x1000; // 0xCC000 = 835,584 bytes
const XDVDFS_VD_OFFSET = 32 * SECTOR_SIZE; // 0x10000

const MAGIC_BYTES = new TextEncoder().encode(XDVDFS_MAGIC);

export interface DetectedGodPackage {
  id: string;
  titleName: string;
  titleId: string;
  contentType: number;
  contentTypeLabel: string;
  dataDirPath: string;
  enhancedGdf: boolean;
  chunks: File[]; // Sorted Data0000, Data0001, ...
  totalBytes: number;
}

export interface GodConvertProgress {
  currentChunk: string;
  processedChunks: number;
  totalChunks: number;
  processedBytes: number;
  totalBytes: number;
}

function readBe32(view: DataView, offset: number): number {
  return view.getUint32(offset, false);
}

function decodeUtf16Be(bytes: Uint8Array, offset: number, maxChars: number): string {
  let out = '';
  for (let i = 0; i < maxChars; i++) {
    const pos = offset + i * 2;
    if (pos + 1 >= bytes.length) break;
    const code = (bytes[pos] << 8) | bytes[pos + 1];
    if (code === 0) break;
    if (code >= 0x20) {
      out += String.fromCharCode(code);
    }
  }
  return out.trim();
}

function getContentTypeLabel(contentType: number): string {
  switch (contentType) {
    case 0x00007000:
      return 'Games on Demand';
    case 0x00004000:
      return 'Installed Disc';
    case 0x00005000:
      return 'Xbox Original';
    default:
      return 'Xbox 360 SVOD';
  }
}

function matchesVdAt(bytes: Uint8Array, offset: number): boolean {
  if (offset + SECTOR_SIZE > bytes.length) return false;
  for (let i = 0; i < 20; i++) {
    if (bytes[offset + i] !== MAGIC_BYTES[i]) return false;
    if (bytes[offset + 0x7ec + i] !== MAGIC_BYTES[i]) return false;
  }
  return true;
}

/**
 * Scan a list of files selected from an Xbox 360 USB drive or folder
 * and group any GOD / Installed Disc packages (.data/Data0000..DataNNNN + STFS header).
 */
export async function detectGodPackagesFromFiles(
  files: File[]
): Promise<DetectedGodPackage[]> {
  // Group DataXXXX files by their parent directory path
  const dataDirs = new Map<string, Map<number, File>>();
  const allFilesByPath = new Map<string, File>();

  for (const file of files) {
    const rawRel =
      (file as File & { webkitRelativePath?: string }).webkitRelativePath ||
      file.name;
    const normPath = rawRel.replace(/\\/g, '/').replace(/^\/+/, '');
    allFilesByPath.set(normPath.toLowerCase(), file);

    const lastSlash = normPath.lastIndexOf('/');
    const dirPath = lastSlash >= 0 ? normPath.slice(0, lastSlash) : '';
    const fileName = lastSlash >= 0 ? normPath.slice(lastSlash + 1) : normPath;

    const match = /^data(\d{4})$/i.exec(fileName);
    if (match) {
      const idx = parseInt(match[1], 10);
      if (!dataDirs.has(dirPath)) {
        dataDirs.set(dirPath, new Map());
      }
      dataDirs.get(dirPath)!.set(idx, file);
    }
  }

  const packages: DetectedGodPackage[] = [];

  for (const [dirPath, chunkMap] of dataDirs.entries()) {
    if (!chunkMap.has(0)) continue;

    const chunks: File[] = [];
    let idx = 0;
    let totalBytes = 0;
    while (chunkMap.has(idx)) {
      const f = chunkMap.get(idx)!;
      chunks.push(f);
      totalBytes += f.size;
      idx++;
    }

    let titleName = dirPath.split('/').pop() || 'Xbox360_Game';
    let titleId = 'XBOX360';
    let contentType = 0x00007000;
    let enhancedGdf = false;

    // Look for companion STFS header file (strip ".data")
    if (dirPath.toLowerCase().endsWith('.data')) {
      const headerCandidatePath = dirPath.slice(0, -5).toLowerCase();
      const headerFile = allFilesByPath.get(headerCandidatePath);
      if (headerFile && headerFile.size >= 0x500) {
        try {
          const sliceLen = Math.min(headerFile.size, 0x2000);
          const buf = await headerFile.slice(0, sliceLen).arrayBuffer();
          const bytes = new Uint8Array(buf);
          const magic = String.fromCharCode(
            bytes[0],
            bytes[1],
            bytes[2],
            bytes[3]
          );
          if (magic === 'LIVE' || magic === 'PIRS' || magic === 'CON ') {
            const view = new DataView(buf);
            contentType = readBe32(view, 0x344);
            const tid = readBe32(view, 0x360);
            if (tid !== 0) {
              titleId = tid.toString(16).toUpperCase().padStart(8, '0');
            }
            enhancedGdf = (bytes[0x391] & 0x40) !== 0;

            const disp = decodeUtf16Be(bytes, 0x411, 64);
            const alt =
              bytes.length >= 0x1711 ? decodeUtf16Be(bytes, 0x1691, 64) : '';
            if (disp) titleName = disp;
            else if (alt) titleName = alt;
          }
        } catch {
          // ignore header parse errors and keep folder fallback
        }
      }
    }

    // Fallback: try to infer Title ID from parent folder name (e.g. Content/0000000000000000/4D5307E6/00007000/...)
    if (titleId === 'XBOX360') {
      const parts = dirPath.split('/');
      for (const p of parts) {
        if (/^[0-9A-Fa-f]{8}$/.test(p) && p !== '00007000' && p !== '00004000' && p !== '00005000') {
          titleId = p.toUpperCase();
          break;
        }
      }
    }

    packages.push({
      id: `${dirPath}-${chunks.length}-${totalBytes}`,
      titleName,
      titleId,
      contentType,
      contentTypeLabel: getContentTypeLabel(contentType),
      dataDirPath: dirPath || 'Data0000',
      enhancedGdf,
      chunks,
      totalBytes,
    });
  }

  return packages.sort((a, b) => a.titleName.localeCompare(b.titleName));
}

/**
 * Probe the stripped SVOD data stream across the first chunks to find the exact byte offset
 * of the XDVDFS Volume Descriptor ("MICROSOFT*XBOX*MEDIA").
 */
async function probeSvodVdOffset(chunks: File[]): Promise<number | null> {
  let streamPos = 0;
  const maxProbeChunks = Math.min(chunks.length, 3);

  for (let c = 0; c < maxProbeChunks; c++) {
    const file = chunks[c];
    let filePos = SVOD_HASH_SIZE; // Skip L1 hash table

    while (filePos + SVOD_HASH_SIZE < file.size) {
      filePos += SVOD_HASH_SIZE; // Skip L0 hash table
      const end = Math.min(file.size, filePos + SVOD_L0_DATA_SIZE);
      const slice = await file.slice(filePos, end).arrayBuffer();
      const bytes = new Uint8Array(slice);

      for (let off = 0; off + SECTOR_SIZE <= bytes.length; off += SECTOR_SIZE) {
        if (bytes[off] === 0x4d && bytes[off + 1] === 0x49 && matchesVdAt(bytes, off)) {
          return streamPos + off;
        }
      }

      streamPos += bytes.length;
      filePos = end;
    }
  }

  return null;
}

/**
 * Build a zero-copy Blob (sliced directly from the File handles!) representing the
 * hash-stripped, sector-32-aligned Trimmed XISO image!
 *
 * Because Blob parts reference slices of the original File objects on disk/USB without
 * loading gigabytes into RAM, even a 7.8 GB Xbox 360 GOD game assembles instantly with
 * almost zero memory usage!
 */
export async function buildIsoBlobFromGodPackage(
  pkg: DetectedGodPackage,
  onProgress?: (p: GodConvertProgress) => void
): Promise<Blob> {
  const vdPos = await probeSvodVdOffset(pkg.chunks);
  let prependZeros = 0;
  let skipLeading = 0;

  if (vdPos !== null) {
    if (vdPos < XDVDFS_VD_OFFSET) {
      prependZeros = XDVDFS_VD_OFFSET - vdPos;
    } else {
      skipLeading = vdPos - XDVDFS_VD_OFFSET;
    }
  }

  const parts: BlobPart[] = [];
  let totalOutputBytes = 0;

  if (prependZeros > 0) {
    parts.push(new Uint8Array(prependZeros));
    totalOutputBytes += prependZeros;
  }

  let remainingSkip = skipLeading;
  let processedInputBytes = 0;

  for (let c = 0; c < pkg.chunks.length; c++) {
    const file = pkg.chunks[c];
    onProgress?.({
      currentChunk: file.name,
      processedChunks: c + 1,
      totalChunks: pkg.chunks.length,
      processedBytes: processedInputBytes,
      totalBytes: pkg.totalBytes,
    });

    let filePos = SVOD_HASH_SIZE; // Skip L1 hash table (0x1000)
    while (filePos + SVOD_HASH_SIZE < file.size) {
      filePos += SVOD_HASH_SIZE; // Skip L0 hash table (0x1000)
      const end = Math.min(file.size, filePos + SVOD_L0_DATA_SIZE);
      const dataLen = end - filePos;

      if (dataLen > 0) {
        if (remainingSkip >= dataLen) {
          remainingSkip -= dataLen;
        } else {
          const startSlice = filePos + remainingSkip;
          const sliceLen = end - startSlice;
          remainingSkip = 0;
          parts.push(file.slice(startSlice, end));
          totalOutputBytes += sliceLen;
        }
      }
      filePos = end;
    }

    processedInputBytes += file.size;
  }

  const mod = totalOutputBytes % SECTOR_SIZE;
  if (mod !== 0) {
    parts.push(new Uint8Array(SECTOR_SIZE - mod));
  }

  onProgress?.({
    currentChunk: pkg.titleName,
    processedChunks: pkg.chunks.length,
    totalChunks: pkg.chunks.length,
    processedBytes: pkg.totalBytes,
    totalBytes: pkg.totalBytes,
  });

  return new Blob(parts, { type: 'application/octet-stream' });
}

/**
 * Stream-write the converted XISO directly to a FileSystemWritableFileStream
 * (when showSaveFilePicker is supported on desktop browsers) so multi-GB ISOs save smoothly.
 */
export async function streamGodPackageToWritable(
  pkg: DetectedGodPackage,
  writable: {
    write: (data: Blob | Uint8Array) => Promise<void>;
    close: () => Promise<void>;
  },
  onProgress?: (p: GodConvertProgress) => void
): Promise<number> {
  const vdPos = await probeSvodVdOffset(pkg.chunks);
  let prependZeros = 0;
  let skipLeading = 0;

  if (vdPos !== null) {
    if (vdPos < XDVDFS_VD_OFFSET) {
      prependZeros = XDVDFS_VD_OFFSET - vdPos;
    } else {
      skipLeading = vdPos - XDVDFS_VD_OFFSET;
    }
  }

  let totalOutputBytes = 0;

  if (prependZeros > 0) {
    await writable.write(new Uint8Array(prependZeros));
    totalOutputBytes += prependZeros;
  }

  let remainingSkip = skipLeading;
  let processedInputBytes = 0;

  for (let c = 0; c < pkg.chunks.length; c++) {
    const file = pkg.chunks[c];
    onProgress?.({
      currentChunk: file.name,
      processedChunks: c + 1,
      totalChunks: pkg.chunks.length,
      processedBytes: processedInputBytes,
      totalBytes: pkg.totalBytes,
    });

    let filePos = SVOD_HASH_SIZE;
    while (filePos + SVOD_HASH_SIZE < file.size) {
      filePos += SVOD_HASH_SIZE;
      const end = Math.min(file.size, filePos + SVOD_L0_DATA_SIZE);
      const dataLen = end - filePos;

      if (dataLen > 0) {
        if (remainingSkip >= dataLen) {
          remainingSkip -= dataLen;
        } else {
          const startSlice = filePos + remainingSkip;
          const sliceLen = end - startSlice;
          remainingSkip = 0;
          await writable.write(file.slice(startSlice, end));
          totalOutputBytes += sliceLen;
        }
      }
      filePos = end;
    }

    processedInputBytes += file.size;
  }

  const mod = totalOutputBytes % SECTOR_SIZE;
  if (mod !== 0) {
    const pad = SECTOR_SIZE - mod;
    await writable.write(new Uint8Array(pad));
    totalOutputBytes += pad;
  }

  await writable.close();
  return totalOutputBytes;
}

export function sanitizeIsoFilename(title: string, titleId: string): string {
  const clean = title
    .replace(/[<>:"/\\|?*\x00-\x1F]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
  const base = clean.length > 0 ? clean : titleId || 'xbox360_game';
  return `${base}.xiso.iso`;
}
