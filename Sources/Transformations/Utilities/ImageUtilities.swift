import Foundation
import CSTBIMAGE

func loadImageFromResources(name: String) -> (pixels: UnsafeMutablePointer<UInt8>, width: Int32, height: Int32, channels: Int32)? {
  guard let url = Bundle.module.url(forResource: name, withExtension: nil) else {
    print("Resource not found: \(name)")
    return nil
  }
  
  var width: Int32 = 0
  var height: Int32 = 0
  var channels: Int32 = 0
  
  guard let data = url.path.withCString({ cString in
    stbi_load(cString, &width, &height, &channels, 0)
  }) else {
    print("Failed to load image: \(name)")
    return nil
  }
  return (pixels: data, width: width, height: height, channels: channels)
}
