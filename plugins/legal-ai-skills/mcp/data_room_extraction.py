"""Bounded local extraction. Originals are never modified; no network calls."""
import csv
import email
import io
import os
import posixpath
import shutil
import subprocess
import tempfile
import zipfile
from email import policy
from html.parser import HTMLParser
from pathlib import Path
from xml.etree import ElementTree as ET

MAX_TEXT = 2_000_000
MAX_PAGES = 2000
SUPPORTED = {'.txt', '.md', '.csv', '.html', '.htm', '.eml', '.docx', '.xlsx', '.pptx', '.pdf'}


def engine(name, variable):
    configured = os.environ.get(variable)
    if configured:
        return configured if Path(configured).is_file() and os.access(configured, os.X_OK) else None
    return shutil.which(name)


def status():
    try:
        import pymupdf  # optional installed dependency, never installed implicitly
        pymupdf_available = True
    except ImportError:
        pymupdf_available = False
    return {'native_formats': sorted(SUPPORTED - {'.pdf'}),
            'pdf_text_available': bool(engine('pdftotext', 'LEGAL_AI_PDFTOTEXT_PATH') or pymupdf_available),
            'pdftotext': bool(engine('pdftotext', 'LEGAL_AI_PDFTOTEXT_PATH')),
            'pymupdf': pymupdf_available,
            'ocr_available': bool(engine('ocrmypdf', 'VCLO_OCRMYPDF_PATH'))}


class PlainHTML(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.skip = 0
        self.parts = []
    def handle_starttag(self, tag, attrs):
        if tag in ('script', 'style'): self.skip += 1
        if tag in ('p', 'div', 'br', 'tr', 'li', 'h1', 'h2', 'h3'): self.parts.append('\n')
    def handle_endtag(self, tag):
        if tag in ('script', 'style'): self.skip = max(0, self.skip - 1)
    def handle_data(self, data):
        if not self.skip: self.parts.append(data)


def html_text(value):
    parser = PlainHTML(); parser.feed(value)
    return ''.join(parser.parts)


def zip_open(data):
    archive = zipfile.ZipFile(io.BytesIO(data))
    infos = archive.infolist()
    if len(infos) > 3000 or sum(i.file_size for i in infos) > 40_000_000:
        raise ValueError('Office archive exceeds bounded extraction limits')
    return archive


def run_engine(command, timeout=45):
    # No shell; command paths are host configuration, not document instructions.
    with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
        try:
            result = subprocess.run(command, stdin=subprocess.DEVNULL, stdout=out, stderr=err, timeout=timeout)
        except subprocess.TimeoutExpired:
            raise ValueError('Local extraction timed out; coverage is incomplete') from None
        if result.returncode:
            raise ValueError('Local extraction engine failed; document may be encrypted, malformed or unsupported')
        out.seek(0, 2)
        if out.tell() > 10_000_000: raise ValueError('Extraction output exceeds its bounded limit')
        out.seek(0)
        return out.read()


def extract(data, suffix, ocr=False, language='eng'):
    suffix = suffix.lower()
    if suffix not in SUPPORTED: raise ValueError('Unsupported file format')
    units, warnings, gaps = [], [], []
    method = suffix.lstrip('.') + '-native'
    page_count = None
    derived = None
    text_size = 0
    def add(value, kind, locator, page=None, **extra):
        nonlocal text_size
        text_size += len(value)
        if text_size > MAX_TEXT or len(units) >= 10000: raise ValueError('Extracted text/unit count exceeds the bounded index limit; split the document')
        if value.strip(): units.append({'text': value, 'kind': kind, 'locator': locator, 'page': page, **extra})
    if suffix in ('.txt', '.md'):
        value = data.decode('utf-8-sig')
        # Form feeds only count as supplied page boundaries, not verified PDF pagination.
        for n, line in enumerate(value.splitlines(), 1): add(line, 'line', f'line {n}', line_start=n, line_end=n)
    elif suffix == '.csv':
        for n, row in enumerate(csv.reader(io.StringIO(data.decode('utf-8-sig'))), 1):
            add(' | '.join(row), 'row', f'CSV row {n}')
    elif suffix in ('.html', '.htm'):
        value = html_text(data.decode('utf-8-sig'))
        for n, line in enumerate(value.splitlines(), 1): add(line, 'extracted_line', f'HTML text line {n}')
        warnings.append('HTML locators refer to the retained extracted text, not original rendered page numbers.')
    elif suffix == '.eml':
        msg = email.message_from_bytes(data, policy=policy.default)
        add('\n'.join(f'{key}: {msg.get(key, "")}' for key in ['From', 'To', 'Date', 'Subject']), 'email_header', 'email headers')
        for n, part in enumerate(msg.walk(), 1):
            if part.get_content_disposition() == 'attachment':
                gaps.append(f'Email MIME part {n}: attachment not ingested; ingest separately')
                continue
            if part.get_content_type() in ('text/plain', 'text/html'):
                content = part.get_content()
                if part.get_content_type() == 'text/html': content = html_text(content)
                add(content, 'email_part', f'MIME part {n}')
    elif suffix == '.docx':
        with zip_open(data) as z:
            names = [n for n in z.namelist() if n == 'word/document.xml' or (n.startswith('word/') and Path(n).name.startswith(('header', 'footer', 'footnotes', 'endnotes', 'comments')) and n.endswith('.xml'))]
            if 'word/document.xml' not in names: raise ValueError('DOCX main document is missing')
            for name in sorted(names):
                root = ET.fromstring(z.read(name))
                ns = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
                for n, para in enumerate(root.iter(ns+'p'), 1):
                    def marked(node):
                        if node.tag in (ns+'t',ns+'delText'): return node.text or ''
                        if node.tag==ns+'tab': return '\t'
                        if node.tag==ns+'br': return '\n'
                        inner=''.join(marked(child) for child in node)
                        if node.tag==ns+'del': return '[DELETED TEXT: '+inner+']'
                        if node.tag==ns+'ins': return '[INSERTED TEXT: '+inner+']'
                        return inner
                    value=marked(para)
                    add(value, 'paragraph', f'{name} paragraph {n}')
                if any(x.tag in (ns+'ins', ns+'del') for x in root.iter()): gaps.append(f'{name}: tracked changes require visual review; extracted insertions/deletions are not reconciled')
            if any(n.startswith(('word/embeddings/', 'word/media/')) for n in z.namelist()): gaps.append('DOCX embedded objects/images are not OCR-indexed; review separately')
            warnings.append('DOCX paragraph locators preserve package parts; no reliable rendered pagination is claimed.')
    elif suffix == '.xlsx':
        with zip_open(data) as z:
            ns = '{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
            shared = []
            if 'xl/sharedStrings.xml' in z.namelist():
                shared = [''.join(t.text or '' for t in si.iter(ns+'t')) for si in ET.fromstring(z.read('xl/sharedStrings.xml')).iter(ns+'si')]
            relationships = {r.attrib['Id']: r.attrib['Target'] for r in ET.fromstring(z.read('xl/_rels/workbook.xml.rels'))}
            workbook = ET.fromstring(z.read('xl/workbook.xml'))
            for sheet in workbook.iter(ns+'sheet'):
                target = relationships.get(sheet.attrib.get('{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id'))
                if not target: raise ValueError('Workbook sheet relationship is missing')
                name = target.lstrip('/') if target.startswith('/') else posixpath.normpath('xl/'+target)
                if not name.startswith('xl/worksheets/'): raise ValueError('Unsupported workbook sheet target')
                for row in ET.fromstring(z.read(name)).iter(ns+'row'):
                    cells = []
                    for c in row.iter(ns+'c'):
                        value = c.findtext(ns+'v', '')
                        if c.attrib.get('t') == 's': value = shared[int(value)] if value else ''
                        if c.attrib.get('t') == 'inlineStr': value = ''.join(t.text or '' for t in c.iter(ns+'t'))
                        formula = c.findtext(ns+'f')
                        cells.append(f'{c.attrib.get("r", "?")}: '+ (f'={formula} [cached: {value}]' if formula is not None else value))
                    add(' | '.join(cells), 'worksheet_row', f'{sheet.attrib["name"]}!row {row.attrib.get("r", "?")}')
            warnings.append('Spreadsheet formula results are cached source values, not recalculated; hidden sheets/rows are included.')
            if any(n.startswith(('xl/drawings/', 'xl/charts/', 'xl/embeddings/')) for n in z.namelist()): gaps.append('Workbook drawings/charts/embedded content require separate review')
    elif suffix == '.pptx':
        with zip_open(data) as z:
            for name in sorted(n for n in z.namelist() if n.startswith('ppt/slides/slide') and n.endswith('.xml') and '/_rels/' not in n):
                slide = Path(name).stem.removeprefix('slide')
                root = ET.fromstring(z.read(name))
                value = '\n'.join(t.text or '' for t in root.iter('{http://schemas.openxmlformats.org/drawingml/2006/main}t'))
                add(value, 'slide', f'slide {slide}')
            gaps.append('Presentation extraction indexes slide text only; images, notes and embedded content require separate review')
    elif suffix == '.pdf':
        method = 'pdf-text'
        with tempfile.TemporaryDirectory(prefix='legal-data-room-extract-') as temporary:
            source = Path(temporary)/'source.pdf'; source.write_bytes(data)
            selected = source
            if ocr:
                ocr_engine = engine('ocrmypdf', 'VCLO_OCRMYPDF_PATH')
                if not ocr_engine: raise ValueError('OCR requested but OCRmyPDF is unavailable')
                if not language or any(c not in 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_+' for c in language): raise ValueError('Invalid OCR language code')
                selected = Path(temporary)/'ocr.pdf'
                run_engine([ocr_engine, '--skip-text', '--language', language, str(source), str(selected)], 60)
                if selected.stat().st_size > 50_000_000: raise ValueError('OCR derivative exceeds storage limit')
                derived = selected.read_bytes(); method = 'ocrmypdf+pdf-text'
                warnings.append('OCR text is machine-generated and unverified; check material quotations against original page images.')
            pdftotext = engine('pdftotext', 'LEGAL_AI_PDFTOTEXT_PATH')
            if pdftotext:
                value = run_engine([pdftotext, '-layout', '-enc', 'UTF-8', str(selected), '-']).decode('utf-8')
                pages = value.split('\f')
                if pages and not pages[-1].strip(): pages.pop()
            else:
                try: import pymupdf
                except ImportError: raise ValueError('PDF extraction needs pdftotext or installed PyMuPDF; neither is available') from None
                with pymupdf.open(selected) as document:
                    if document.needs_pass: raise ValueError('Encrypted PDF requires an authorised decrypted copy')
                    if document.page_count > MAX_PAGES: raise ValueError('PDF exceeds page limit')
                    pages = [page.get_text() for page in document]
            page_count = len(pages)
            if page_count > MAX_PAGES: raise ValueError('PDF exceeds page limit')
            for n, value in enumerate(pages, 1):
                if not value.strip(): gaps.append(f'PDF page {n}: no extractable text; may be blank or require OCR')
                add(value, 'page', f'PDF page {n}', page=n)
    if sum(len(u['text']) for u in units) > MAX_TEXT: raise ValueError('Extracted text exceeds per-document index limit; split the document')
    if not units: raise ValueError('No indexable text; extraction/OCR or separate review is required')
    return {'units': units, 'method': method, 'warnings': warnings, 'gaps': gaps, 'page_count': page_count, 'derived': derived}
