// Joins PNG frames to a GIF. macOS only.
// Run: swift tool/make_gif.swift <folder with frames> <output.gif>
import Foundation
import ImageIO
import UniformTypeIdentifiers

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
let output = URL(fileURLWithPath: CommandLine.arguments[2])
let frames = try FileManager.default
  .contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
  .filter { $0.pathExtension == "png" }
  .sorted { $0.path < $1.path }
let gif = CGImageDestinationCreateWithURL(
  output as CFURL, UTType.gif.identifier as CFString, frames.count, nil)!
CGImageDestinationSetProperties(
  gif,
  [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]]
    as CFDictionary)
for frame in frames {
  let source = CGImageSourceCreateWithURL(frame as CFURL, nil)!
  let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
  CGImageDestinationAddImage(
    gif, image,
    [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 0.04]]
      as CFDictionary)
}
print(CGImageDestinationFinalize(gif) ? "Wrote \(frames.count) frames" : "Failed")
