// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "Transformations",
  products: [
    .executable(name: "Transformations", targets: ["Transformations"])
  ],
  dependencies: [
  ],
  targets: [
    .systemLibrary(
      name: "CGLFW",
      pkgConfig: "glfw3",
      providers: [
        .brew(["glfw"])
      ]
    ),
    .target(
      name: "CGLAD",
      publicHeadersPath: "include"
    ),
    .target(
      name: "CGLLOADER",
      dependencies: ["CGLFW", "CGLAD"],
      publicHeadersPath: "."
    ),
    .target(
      name: "CSTBIMAGE",
      publicHeadersPath: "."
    ),
    .executableTarget(
      name: "Transformations",
      dependencies: ["CGLFW", "CGLAD", "CGLLOADER", "CSTBIMAGE"],
      resources: [
        .process("Resources")
      ],
      linkerSettings: [
        .linkedFramework("OpenGL")
      ]
    )
  ]
)
