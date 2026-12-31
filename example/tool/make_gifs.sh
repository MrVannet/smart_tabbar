#!/bin/sh
# Joins the frames of gif_frames_test.dart to GIFs. macOS only.
set -e
cd "$(dirname "$0")/.."
swiftc -O -o build/make_gif tool/make_gif.swift
for folder in build/gif_frames/*/*; do
  target="../screenshots/${folder#build/gif_frames/}.gif"
  mkdir -p "$(dirname "$target")"
  build/make_gif "$folder" "$target"
done
