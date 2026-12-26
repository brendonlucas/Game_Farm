#!/usr/bin/env python3
"""Cria uma cópia ZIP para análise do Godot, sem alterar o projeto.
Python 3.8+; não precisa instalar bibliotecas.
"""
import argparse
import os
import sys
import zipfile
from collections import Counter
from datetime import datetime
from pathlib import Path

# Pastas geradas pelo editor, controle de versão e caches de ferramentas.
CACHE_DIRS = {'.godot', '.git', '.svn', '.hg', '__pycache__', '.pytest_cache', '.mypy_cache'}
# Somente imagens nas duas pastas pesadas; recursos de animação e textos ficam.
NPC_VISUAL_DIRS = {
    ('assets', 'sprites', 'npcs', 'spritesheets'),
    ('assets', 'sprites', 'npcs', 'portraits'),
}
IMAGE_EXTS = {'.png', '.jpg', '.jpeg', '.webp', '.bmp', '.tga', '.gif', '.svg', '.ase', '.aseprite', '.psd', '.ora', '.avif', '.tif', '.tiff', '.exr', '.dds', '.ktx', '.ktx2', '.hdr', '.xcf'}
ARCHIVE_EXTS = {'.zip', '.7z', '.rar', '.tar', '.gz', '.tgz'}
JUNK_NAMES = {'thumbs.db', 'desktop.ini', '.ds_store'}


def find_project(start):
    start = start.resolve()
    for folder in (start, *start.parents):
        if (folder / 'project.godot').is_file():
            return folder
    return None


def choose_project(arg):
    if arg:
        folder = Path(arg).expanduser().resolve()
    else:
        folder = find_project(Path(__file__).parent) or find_project(Path.cwd())
        if folder is None:
            raw = input('Cole o caminho da pasta do projeto Godot: ').strip().strip('"')
            if not raw:
                raise ValueError('Nenhuma pasta informada.')
            folder = Path(raw).expanduser().resolve()
    if not (folder / 'project.godot').is_file():
        raise ValueError('A pasta precisa conter o arquivo project.godot: ' + str(folder))
    return folder


def reason(rel, args):
    parts = tuple(p.casefold() for p in rel.parts)
    name = parts[-1]
    if name in JUNK_NAMES or name.endswith(('.pyc', '.pyo')):
        return 'Arquivos temporários'
    if Path(name).suffix in ARCHIVE_EXTS and not args.incluir_compactados:
        return 'ZIPs e outros arquivos compactados'
    if not args.incluir_npcs and any(parts[:len(prefix)] == prefix for prefix in NPC_VISUAL_DIRS):
        original = name[:-7] if name.endswith('.import') else name
        if Path(original).suffix in IMAGE_EXTS:
            return 'Spritesheets e retratos dos NPCs'
    if not args.incluir_import and name.endswith('.import'):
        return 'Metadados .import'
    return None


def collect(root, args):
    included = []
    skipped = Counter()
    skipped_bytes = Counter()
    skipped_dirs = Counter()
    script = Path(__file__).resolve()

    def walk_error(err):
        raise err

    for current, dirs, files in os.walk(root, topdown=True, followlinks=False, onerror=walk_error):
        folder = Path(current)
        kept = []
        for name in sorted(dirs, key=str.casefold):
            path = folder / name
            if path.is_symlink() or getattr(path, 'is_junction', lambda: False)():
                skipped_dirs['Links de diretório'] += 1
            elif name.casefold() in CACHE_DIRS:
                skipped_dirs[name.casefold()] += 1
            else:
                kept.append(name)
        dirs[:] = kept
        for name in sorted(files, key=str.casefold):
            path = folder / name
            rel = path.relative_to(root)
            if path.is_symlink():
                skipped['Links de arquivo'] += 1
                continue
            if not path.is_file():
                skipped['Arquivos especiais'] += 1
                continue
            if path.resolve() == script:
                skipped['Este script'] += 1
                continue
            why = reason(rel, args)
            size = path.stat().st_size
            if why:
                skipped[why] += 1
                skipped_bytes[why] += size
            else:
                included.append((path, rel, size))
    return included, skipped, skipped_bytes, skipped_dirs


def mb(n):
    return f'{n / (1024 ** 2):.2f} MiB'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('projeto', nargs='?', help='Pasta que contém project.godot')
    parser.add_argument('--incluir-npcs', action='store_true', help='Inclui spritesheets e retratos dos NPCs')
    imports = parser.add_mutually_exclusive_group()
    imports.add_argument('--incluir-import', action='store_true', help='Inclui os arquivos auxiliares .import (por padrão ignorados)')
    imports.add_argument('--sem-import', dest='incluir_import', action='store_false', help='Ignora os arquivos auxiliares .import (padrão)')
    parser.set_defaults(incluir_import=False)
    parser.add_argument('--incluir-compactados', action='store_true', help='Inclui arquivos ZIP/RAR/7z e similares já existentes')
    args = parser.parse_args()
    root = choose_project(args.projeto)
    output = root.parent / (root.name + '_analise_' + datetime.now().strftime('%Y%m%d_%H%M%S') + '.zip')
    # Nunca sobrescreve um ZIP existente e nunca escreve dentro do projeto.
    i = 1
    while output.exists():
        output = output.with_name(output.stem.rsplit('_copia', 1)[0] + f'_copia{i}.zip')
        i += 1
    print('\nProjeto:', root)
    print('Destino:', output)
    print('Lendo a lista de arquivos...')
    included, skipped, skipped_bytes, skipped_dirs = collect(root, args)
    total = len(included)
    if not total:
        raise ValueError('Nenhum arquivo para compactar.')
    print(f'Compactando {total} arquivos ({mb(sum(x[2] for x in included))} antes da compressão)...')
    created = False
    try:
        with zipfile.ZipFile(output, 'x', compression=zipfile.ZIP_DEFLATED, compresslevel=6, allowZip64=True) as z:
            created = True
            for i, (path, rel, _) in enumerate(included, 1):
                # project.godot e demais arquivos ficam na raiz do ZIP.
                z.write(path, arcname=rel.as_posix())
                if i % 100 == 0 or i == total:
                    print(f'\r{i}/{total} arquivos ({i * 100 // total}%)', end='', flush=True)
        print('\nVerificando a integridade do ZIP...')
        with zipfile.ZipFile(output, 'r') as z:
            bad = z.testzip()
            if bad is not None:
                raise RuntimeError('Erro de integridade: ' + bad)
            if 'project.godot' not in z.namelist() or len(z.infolist()) != total:
                raise RuntimeError('A lista do ZIP não corresponde aos arquivos selecionados.')
    except BaseException:
        # Em caso de falha, remove somente a saída incompleta criada nesta execução.
        # Nenhum arquivo do projeto é excluído.
        if created:
            try:
                output.unlink()
            except OSError:
                pass
        raise
    print('\nZIP criado e verificado com sucesso!')
    print('Arquivos incluídos:', total)
    for why, count in sorted(skipped.items()):
        print(f'Ignorados - {why}: {count} ({mb(skipped_bytes[why])})')
    for why, count in sorted(skipped_dirs.items()):
        print(f'Pastas ignoradas - {why}: {count} (conteúdo não percorrido)')
    print('Tamanho final:', mb(output.stat().st_size))
    print('Arquivo:', output)
    print('O projeto original não foi alterado.')


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        print('\nOperação cancelada.')
        sys.exit(130)
    except Exception as exc:
        print('\nERRO:', exc, file=sys.stderr)
        if os.name == 'nt' and len(sys.argv) == 1 and sys.stdin.isatty():
            input('Pressione Enter para sair...')
        sys.exit(1)
    if os.name == 'nt' and len(sys.argv) == 1 and sys.stdin.isatty():
        input('\nPressione Enter para sair...')
