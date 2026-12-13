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

// ============================================================================
// Xbox 360 USB Interactive Directory Tree Explorer (Content, Games, DLCs, TUs)
// ============================================================================

export type UsbItemKind =
  | 'folder'
  | 'content_root'
  | 'profile'
  | 'title_id'
  | 'god_category'
  | 'dlc_category'
  | 'tu_category'
  | 'xbla_category'
  | 'save_category'
  | 'god_data'
  | 'god_header'
  | 'stfs_dlc'
  | 'stfs_other'
  | 'file';

export interface UsbTreeNode {
  id: string;
  name: string;
  path: string; // normalized relative path, e.g. "/Content/0000000000000000/4D5307E6"
  isDirectory: boolean;
  sizeBytes: number;
  file?: File;
  children: UsbTreeNode[];
  displayLabel: string; // e.g. "Games on Demand", "DLC / Add-Ons", or decoded STFS title
  titleId?: string;
  kind: UsbItemKind;
  godPackage?: DetectedGodPackage; // Present ONLY on SVOD/GOD convertible items
  isDownloadOnlyCategory: boolean; // True on DLC (00000002), Title Updates (000B0000), XBLA, Saves
}

export interface XboxUsbTreeResult {
  rootLabel: string; // Decoded from name.txt (UTF-16BE) or root folder name
  rootNode: UsbTreeNode;
  nodeByPath: Map<string, UsbTreeNode>;
  godPackages: DetectedGodPackage[];
  isXbox360Drive: boolean;
}

function decodeUtf16Le(bytes: Uint8Array, offset: number, maxChars: number): string {
  let out = '';
  for (let i = 0; i < maxChars; i++) {
    const pos = offset + i * 2;
    if (pos + 1 >= bytes.length) break;
    const code = bytes[pos] | (bytes[pos + 1] << 8);
    if (code === 0) break;
    if (code >= 0x20) out += String.fromCharCode(code);
  }
  return out.trim();
}

export async function decodeXboxNameTxt(file: File): Promise<string> {
  const len = Math.min(file.size, 512);
  if (len === 0) return '';
  const bytes = new Uint8Array(await file.slice(0, len).arrayBuffer());
  if (bytes.length >= 2 && bytes[0] === 0xfe && bytes[1] === 0xff) {
    return decodeUtf16Be(bytes, 2, (bytes.length - 2) >> 1);
  }
  if (bytes.length >= 2 && bytes[0] === 0xff && bytes[1] === 0xfe) {
    return decodeUtf16Le(bytes, 2, (bytes.length - 2) >> 1);
  }
  return new TextDecoder('utf-8').decode(bytes).replace(/\0/g, '').trim();
}

function classifyXboxFolderName(name: string): {
  label: string;
  kind: UsbItemKind;
  downloadOnly: boolean;
} {
  const upper = name.toUpperCase();
  if (upper === 'CONTENT') {
    return { label: 'Xbox 360 Content', kind: 'content_root', downloadOnly: true };
  }
  if (upper === 'XBOX360') {
    return { label: 'Xbox 360 System Storage', kind: 'content_root', downloadOnly: true };
  }
  if (upper === '0000000000000000') {
    return { label: 'Shared Games & DLCs', kind: 'profile', downloadOnly: true };
  }
  if (/^E000[0-9A-F]{12}$/.test(upper)) {
    return { label: 'Xbox Profile', kind: 'profile', downloadOnly: true };
  }
  if (upper === '00007000') {
    return { label: 'Games on Demand (XISO)', kind: 'god_category', downloadOnly: false };
  }
  if (upper === '00004000') {
    return { label: 'Installed Disc (XISO)', kind: 'god_category', downloadOnly: false };
  }
  if (upper === '00005000') {
    return { label: 'Xbox Original (XISO)', kind: 'god_category', downloadOnly: false };
  }
  if (upper === '00000002') {
    return { label: 'DLC / Add-Ons (Download)', kind: 'dlc_category', downloadOnly: true };
  }
  if (upper === '000B0000') {
    return { label: 'Title Updates (Download)', kind: 'tu_category', downloadOnly: true };
  }
  if (upper === '000D0000') {
    return { label: 'Xbox Live Arcade (Download)', kind: 'xbla_category', downloadOnly: true };
  }
  if (upper === '00000001') {
    return { label: 'Saved Games (Download)', kind: 'save_category', downloadOnly: true };
  }
  if (upper === '00080000') {
    return { label: 'Demos', kind: 'folder', downloadOnly: true };
  }
  if (upper === '00030000') {
    return { label: 'Themes', kind: 'folder', downloadOnly: true };
  }
  if (upper === '00020000') {
    return { label: 'Gamer Pictures', kind: 'folder', downloadOnly: true };
  }
  if (/^[0-9A-F]{8}$/.test(upper)) {
    return { label: `Title ID ${upper}`, kind: 'title_id', downloadOnly: false };
  }
  return { label: '', kind: 'folder', downloadOnly: false };
}

function getStfsContentTypeMeta(contentType: number): {
  label: string;
  kind: UsbItemKind;
  downloadOnly: boolean;
} {
  switch (contentType) {
    case 0x00007000:
      return { label: 'Games on Demand', kind: 'god_header', downloadOnly: false };
    case 0x00004000:
      return { label: 'Installed Disc', kind: 'god_header', downloadOnly: false };
    case 0x00005000:
      return { label: 'Xbox Original', kind: 'god_header', downloadOnly: false };
    case 0x00000002:
      return { label: 'DLC / Add-On', kind: 'stfs_dlc', downloadOnly: true };
    case 0x000b0000:
      return { label: 'Title Update', kind: 'stfs_other', downloadOnly: true };
    case 0x000d0000:
      return { label: 'Xbox Live Arcade', kind: 'stfs_other', downloadOnly: true };
    case 0x00000001:
      return { label: 'Saved Game', kind: 'stfs_other', downloadOnly: true };
    default:
      return { label: 'Xbox 360 Package', kind: 'stfs_other', downloadOnly: true };
  }
}

async function peekStfsHeader(file: File): Promise<{
  displayName: string;
  titleName: string;
  titleId: string;
  contentType: number;
} | null> {
  if (file.size < 0x500) return null;
  try {
    const sliceLen = Math.min(file.size, 0x1800);
    const buf = await file.slice(0, sliceLen).arrayBuffer();
    const bytes = new Uint8Array(buf);
    const magic = String.fromCharCode(bytes[0], bytes[1], bytes[2], bytes[3]);
    if (magic !== 'LIVE' && magic !== 'PIRS' && magic !== 'CON ') {
      return null;
    }
    const view = new DataView(buf);
    const contentType = readBe32(view, 0x344);
    const tid = readBe32(view, 0x360);
    const titleId = tid ? tid.toString(16).toUpperCase().padStart(8, '0') : '';
    const displayName = decodeUtf16Be(bytes, 0x411, 64);
    const titleName =
      bytes.length >= 0x1711 ? decodeUtf16Be(bytes, 0x1691, 64) : '';
    return { displayName, titleName, titleId, contentType };
  } catch {
    return null;
  }
}

/**
 * Build an interactive navigable directory tree from a selected USB drive or folder.
 * Decodes name.txt, maps Xbox 360 folder types (Games, DLCs, Title Updates, Saves),
 * peeks STFS packages, and attaches GOD packages ONLY to convertible SVOD items.
 */
export async function buildXboxUsbTreeFromFiles(
  files: File[]
): Promise<XboxUsbTreeResult> {
  const godPackages = await detectGodPackagesFromFiles(files);
  const godByDataDirLower = new Map<string, DetectedGodPackage>();
  const godByHeaderPathLower = new Map<string, DetectedGodPackage>();

  // Detect common root folder name from webkitRelativePath (e.g. "NO NAME/Content/...")
  let commonRootFolder = '';
  for (const f of files) {
    const rawRel =
      (f as File & { webkitRelativePath?: string }).webkitRelativePath || '';
    if (rawRel.includes('/')) {
      commonRootFolder = rawRel.split('/')[0];
      break;
    }
  }

  function stripCommonRoot(rawPath: string): string {
    const norm = rawPath.replace(/\\/g, '/').replace(/^\/+/, '');
    if (commonRootFolder && norm.startsWith(`${commonRootFolder}/`)) {
      return norm.slice(commonRootFolder.length + 1);
    }
    return norm;
  }

  for (const pkg of godPackages) {
    const relDataDir = `/${stripCommonRoot(pkg.dataDirPath)}`.toLowerCase();
    godByDataDirLower.set(relDataDir, pkg);
    if (relDataDir.endsWith('.data')) {
      godByHeaderPathLower.set(relDataDir.slice(0, -5), pkg);
    }
  }

  const rootNode: UsbTreeNode = {
    id: '/',
    name: commonRootFolder || 'USB',
    path: '/',
    isDirectory: true,
    sizeBytes: 0,
    children: [],
    displayLabel: '',
    kind: 'folder',
    isDownloadOnlyCategory: false,
  };

  const nodeByPath = new Map<string, UsbTreeNode>();
  nodeByPath.set('/', rootNode);

  let decodedNameTxt = '';
  let hasContentOrName = godPackages.length > 0;

  function ensureDirectory(dirPath: string): UsbTreeNode {
    const existing = nodeByPath.get(dirPath);
    if (existing) return existing;

    const parts = dirPath.split('/').filter(Boolean);
    let current = rootNode;
    let acc = '';
    for (const part of parts) {
      acc += `/${part}`;
      let child = nodeByPath.get(acc);
      if (!child) {
        const cls = classifyXboxFolderName(part);
        const godPkg = godByDataDirLower.get(acc.toLowerCase());
        const parentDownloadOnly =
          current.isDownloadOnlyCategory &&
          current.kind !== 'content_root' &&
          current.kind !== 'profile';

        child = {
          id: acc,
          name: part,
          path: acc,
          isDirectory: true,
          sizeBytes: 0,
          children: [],
          displayLabel: godPkg
            ? `${godPkg.titleName} · ${godPkg.contentTypeLabel}`
            : cls.label,
          titleId: godPkg?.titleId,
          kind: godPkg ? 'god_data' : cls.kind,
          godPackage: godPkg,
          isDownloadOnlyCategory: godPkg
            ? false
            : cls.downloadOnly || parentDownloadOnly,
        };
        if (
          cls.kind === 'content_root' ||
          cls.kind === 'god_category' ||
          cls.kind === 'dlc_category'
        ) {
          hasContentOrName = true;
        }
        current.children.push(child);
        nodeByPath.set(acc, child);
      }
      current = child;
    }
    return current;
  }

  // Insert all files into the tree
  const stfsCandidateNodes: UsbTreeNode[] = [];

  for (const file of files) {
    const rawRel =
      (file as File & { webkitRelativePath?: string }).webkitRelativePath ||
      file.name;
    const rel = stripCommonRoot(rawRel);
    if (!rel) continue;

    const parts = rel.split('/').filter(Boolean);
    const fileName = parts.pop()!;
    if (fileName === '.DS_Store' || fileName.startsWith('._')) continue;

    const parentPath = parts.length > 0 ? `/${parts.join('/')}` : '/';
    const parentNode = ensureDirectory(parentPath);
    const fullPath = parentPath === '/' ? `/${fileName}` : `${parentPath}/${fileName}`;

    // Decode root name.txt ("Periferica USB" etc.)
    if (parentPath === '/' && fileName.toLowerCase() === 'name.txt') {
      hasContentOrName = true;
      const lbl = await decodeXboxNameTxt(file);
      if (lbl) decodedNameTxt = lbl;
    }

    const godPkg = godByHeaderPathLower.get(fullPath.toLowerCase());
    const inDownloadOnlyFolder =
      parentNode.kind === 'dlc_category' ||
      parentNode.kind === 'tu_category' ||
      parentNode.kind === 'xbla_category' ||
      parentNode.kind === 'save_category';

    const fileNode: UsbTreeNode = {
      id: fullPath,
      name: fileName,
      path: fullPath,
      isDirectory: false,
      sizeBytes: file.size,
      file,
      children: [],
      displayLabel: godPkg
        ? `${godPkg.titleName} · ${godPkg.contentTypeLabel}`
        : parentPath === '/' && fileName.toLowerCase() === 'name.txt' && decodedNameTxt
        ? `Xbox USB Label: "${decodedNameTxt}"`
        : '',
      titleId: godPkg?.titleId,
      kind: godPkg ? 'god_header' : inDownloadOnlyFolder ? 'stfs_dlc' : 'file',
      godPackage: godPkg,
      isDownloadOnlyCategory: !godPkg && inDownloadOnlyFolder,
    };

    parentNode.children.push(fileNode);
    nodeByPath.set(fullPath, fileNode);

    // Peek STFS headers for non-DataXXXX files >= 0x500 bytes (DLCs, Title Updates, XBLA, GOD headers)
    if (
      !godPkg &&
      file.size >= 0x500 &&
      !/^data\d{4}$/i.test(fileName) &&
      !fileName.includes('.')
    ) {
      stfsCandidateNodes.push(fileNode);
    }
  }

  // Peek STFS metadata (bounded to 120 packages for instant UI responsiveness)
  const titleNameByTitleId = new Map<string, string>();
  for (const pkg of godPackages) {
    if (pkg.titleId && pkg.titleId !== 'XBOX360' && pkg.titleName) {
      titleNameByTitleId.set(pkg.titleId.toUpperCase(), pkg.titleName);
    }
  }

  const maxPeek = Math.min(stfsCandidateNodes.length, 120);
  for (let i = 0; i < maxPeek; i++) {
    const node = stfsCandidateNodes[i];
    if (!node.file) continue;
    const meta = await peekStfsHeader(node.file);
    if (!meta) continue;
    hasContentOrName = true;
    const typeMeta = getStfsContentTypeMeta(meta.contentType);
    const titleText = meta.displayName || meta.titleName;
    node.displayLabel = titleText
      ? `${titleText} · ${typeMeta.label}`
      : typeMeta.label;
    node.titleId = meta.titleId || node.titleId;
    node.kind = typeMeta.kind;
    node.isDownloadOnlyCategory = typeMeta.downloadOnly;

    if (meta.titleId && (meta.titleName || meta.displayName)) {
      if (!titleNameByTitleId.has(meta.titleId)) {
        titleNameByTitleId.set(meta.titleId, meta.titleName || meta.displayName);
      }
    }
  }

  // Annotate TitleID folders (e.g. 4D5307E6 -> "Halo 3 (4D5307E6)") and compute folder sizes + sort
  function finalizeTree(node: UsbTreeNode): number {
    if (!node.isDirectory) return node.sizeBytes;
    if (node.kind === 'title_id') {
      const resolved = titleNameByTitleId.get(node.name.toUpperCase());
      if (resolved) {
        node.displayLabel = resolved;
        node.titleId = node.name.toUpperCase();
      }
    }
    let total = 0;
    for (const child of node.children) {
      total += finalizeTree(child);
    }
    node.sizeBytes = total;
    node.children.sort((a, b) => {
      if (a.isDirectory !== b.isDirectory) return a.isDirectory ? -1 : 1;
      if (a.name.toLowerCase() === 'content') return -1;
      if (b.name.toLowerCase() === 'content') return 1;
      return a.name.localeCompare(b.name, undefined, { sensitivity: 'base' });
    });
    return total;
  }

  finalizeTree(rootNode);

  return {
    rootLabel: decodedNameTxt || commonRootFolder || 'Xbox 360 USB',
    rootNode,
    nodeByPath,
    godPackages,
    isXbox360Drive: hasContentOrName,
  };
}

/**
 * Collect all descendant File objects under a directory node (for Download Folder or Create XISO -c).
 */
export function collectDescendantFiles(
  node: UsbTreeNode,
  basePrefix: string = ''
): Array<{ relativePath: string; file: File }> {
  const out: Array<{ relativePath: string; file: File }> = [];
  function walk(curr: UsbTreeNode, relPrefix: string) {
    if (!curr.isDirectory && curr.file) {
      out.push({
        relativePath: relPrefix ? `${relPrefix}/${curr.name}` : curr.name,
        file: curr.file,
      });
      return;
    }
    for (const child of curr.children) {
      const nextPrefix =
        curr === node
          ? basePrefix
          : relPrefix
          ? `${relPrefix}/${curr.name}`
          : curr.name;
      walk(child, nextPrefix);
    }
  }
  walk(node, basePrefix);
  return out;
}
