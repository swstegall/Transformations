@preconcurrency import CGLAD
import CGLFW
import CGLLOADER
import CSTBIMAGE
import simd

let drawAsWireframe = false

let framebufferSizeCallback: GLFWframebuffersizefun = { _, width, height in
  print("Resizing window to \(width)x\(height).")
  glViewport(0, 0, width, height)
}

func processInput(window: OpaquePointer!) {
  if glfwGetKey(window, GLFW_KEY_ESCAPE) == GLFW_PRESS {
    print("Closing window since user hit ESC.")
    glfwSetWindowShouldClose(window, GLFW_TRUE)
  }
}

let vertices: [Float] = [
   // Positions    // Colors      // Texture Coordinates
   0.5,  0.5, 0.0, 1.0, 0.0, 0.0, 1.0, 1.0,
   0.5, -0.5, 0.0, 0.0, 1.0, 0.0, 1.0, 0.0,
  -0.5, -0.5, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0,
  -0.5,  0.5, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0
]

let indices: [GLuint] = [
  0, 1, 3, // First triangle.
  1, 2, 3  // Second triangle.
]

@main
class Transformations {
  static func main() {
    setupOpenGLContext()
    guard let window = glfwCreateWindow(800, 600, "Transformations", nil, nil) else {
      glfwTerminate()
      fatalError("Failed to create GLFW window.")
    }
    
    setupWindow(window: window)
    
    renderLoop(window: window)
    glfwTerminate()
  }
  
  static func setupOpenGLContext() {
    glfwInit()
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4)
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 1)
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE)
    #if(os(macOS))
    glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GL_TRUE)
    #endif
  }
  
  static func setupWindow(window: OpaquePointer!) {
    glfwMakeContextCurrent(window)
    if gladLoadGLLoader(gladSwiftLoader) == 0 {
      fatalError("Failed to initialize GLAD")
    }
    glViewport(0, 0, 800, 600)
    glfwSetFramebufferSizeCallback(window, framebufferSizeCallback)
  }
  
  static func renderLoop(window: OpaquePointer!) {
    // MARK: Shader Setup.
    let shader = Shader(vertexShaderPath: "shader.vs", fragmentShaderPath: "shader.fs")
    
    // MARK: VAO, VBO, and EBO Setup.
    var VAO: GLuint = 0
    var VBO: GLuint = 0
    var EBO: GLuint = 0
    glad_glGenVertexArrays(1, &VAO)
    glGenBuffers(1, &VBO)
    glGenBuffers(1, &EBO)
    glad_glBindVertexArray(VAO)
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), VBO)
    glBufferData(
      GLenum(GL_ARRAY_BUFFER),
      vertices.count * MemoryLayout<Float>.stride,
      vertices,
      GLenum(GL_STATIC_DRAW)
    )
    glBindBuffer(GLenum(GL_ELEMENT_ARRAY_BUFFER), EBO)
    glBufferData(
      GLenum(GL_ELEMENT_ARRAY_BUFFER),
      indices.count * MemoryLayout<Int>.stride,
      indices,
      GLenum(GL_STATIC_DRAW)
    )
    // Position attribute.
    glVertexAttribPointer(
      0,
      3,
      GLenum(GL_FLOAT),
      GLboolean(GLenum(GL_FALSE)),
      GLsizei(8 * MemoryLayout<Float>.stride),
      nil
    )
    glEnableVertexAttribArray(0)
    // Color attribute.
    glVertexAttribPointer(
      1,
      3,
      GLenum(GL_FLOAT),
      GLboolean(GLenum(GL_FALSE)),
      GLsizei(8 * MemoryLayout<Float>.stride),
      UnsafeRawPointer(bitPattern: 3 * MemoryLayout<Float>.stride)
    )
    glEnableVertexAttribArray(1)
    // Texture attribute.
    glVertexAttribPointer(
      2,
      2,
      GLenum(GL_FLOAT),
      GLboolean(GLenum(GL_FALSE)),
      GLsizei(8 * MemoryLayout<Float>.stride),
      UnsafeRawPointer(bitPattern: 6 * MemoryLayout<Float>.stride)
    )
    glEnableVertexAttribArray(2)
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), 0)
    glad_glBindVertexArray(0)
    // MARK: Texture Setup.
    stbi_set_flip_vertically_on_load(GL_TRUE)
    var texture1: GLuint = 0
    glGenTextures(1, &texture1)
    glBindTexture(GLenum(GL_TEXTURE_2D), texture1)
    // Set texture wrapping/filtering options.
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_WRAP_S), GL_REPEAT)
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_WRAP_T), GL_REPEAT)
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_MIN_FILTER), GL_LINEAR)
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_MAG_FILTER), GL_LINEAR)
    // Load and generate the mipmaps for texture 1.
    guard let image1 = loadImageFromResources(name: "container.jpg") else {
      glfwTerminate()
      fatalError("Unable to load image1!")
    }
    glTexImage2D(
      GLenum(GL_TEXTURE_2D),
      0,
      GL_RGB,
      image1.width,
      image1.height,
      0,
      GLenum(GL_RGB),
      GLenum(GL_UNSIGNED_BYTE),
      image1.pixels
    )
    glGenerateMipmap(GLenum(GL_TEXTURE_2D))
    stbi_image_free(image1.pixels)
    // Load and generate the mipmaps for texture 2.
    var texture2: GLuint = 0
    glGenTextures(1, &texture2)
    glBindTexture(GLenum(GL_TEXTURE_2D), texture2)
    // Set texture wrapping/filtering options.
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_WRAP_S), GL_REPEAT)
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_WRAP_T), GL_REPEAT)
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_MIN_FILTER), GL_LINEAR)
    glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_MAG_FILTER), GL_LINEAR)
    guard let image2 = loadImageFromResources(name: "awesomeface.png") else {
      glfwTerminate()
      fatalError("Unable to load image2!")
    }
    glTexImage2D(
      GLenum(GL_TEXTURE_2D),
      0,
      GL_RGB,
      image2.width,
      image2.height,
      0,
      GLenum(GL_RGBA),
      GLenum(GL_UNSIGNED_BYTE),
      image2.pixels
    )
    glGenerateMipmap(GLenum(GL_TEXTURE_2D))
    stbi_image_free(image2.pixels)
    
    if drawAsWireframe {
      glPolygonMode(GLenum(GL_FRONT_AND_BACK), GLenum(GL_LINE))
    }
    
    // MARK: Shader Program Usage.
    shader.use()
    shader.setInt(name: "texture1", value: 0)
    shader.setInt(name: "texture2", value: 1)
    
    while((glfwWindowShouldClose(window) == GLFW_FALSE)) {
      // Input.
      processInput(window: window)
      
      // Rendering commands here.
      // MARK: Background Clear.
      glClearColor(0.2, 0.3, 0.3, 1.0)
      glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
      
      // MARK: Shader Usage.
      let angle: Float = .pi / 2 * Float(glfwGetTime())
      let rotationZ = float4x4(
        SIMD4<Float>(cos(angle), sin(angle), 0, 0),
        SIMD4<Float>(-sin(angle), cos(angle), 0, 0),
        SIMD4<Float>(0, 0, 1, 0),
        SIMD4<Float>(0, 0, 0, 1)
      )
      let translation = float4x4(
        SIMD4<Float>(1, 0, 0, 0),
        SIMD4<Float>(0, 1, 0, 0),
        SIMD4<Float>(0, 0, 1, 0),
        SIMD4<Float>(0.5, -0.5, 0, 1)
      )
      let transform = translation * rotationZ
      
      withUnsafePointer(to: transform) { ptr in
          ptr.withMemoryRebound(to: GLfloat.self, capacity: 16) { floatPtr in
              glUniformMatrix4fv(
                  glGetUniformLocation(shader.ID, "transform"),
                  1,
                  GLboolean(GLenum(GL_FALSE)),
                  floatPtr
              )
          }
      }
      
      // MARK: Texture usage.
      glActiveTexture(GLenum(GL_TEXTURE0))
      glBindTexture(GLenum(GL_TEXTURE_2D), texture1)
      glActiveTexture(GLenum(GL_TEXTURE1))
      glBindTexture(GLenum(GL_TEXTURE_2D), texture2)
      
      // MARK: VBO, VAO and EBO Usage.
      glad_glBindVertexArray(VAO)
      glDrawElements(GLenum(GL_TRIANGLES), 6, GLenum(GL_UNSIGNED_INT), nil)
      glad_glBindVertexArray(0)
      
      // Check and call events and swap the buffers.
      glfwSwapBuffers(window)
      glfwPollEvents()
    }
    
    glad_glDeleteVertexArrays(1, &VAO);
    glDeleteBuffers(1, &VBO);
  }
}
