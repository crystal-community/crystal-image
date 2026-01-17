require "./buffer"

module Image
  # RGBA8 is an in-memory image storing Color::RGBA8 pixels.
  #
  # This is the most common image type for color images with transparency.
  # Pixels are stored in a contiguous byte buffer (4 bytes per pixel: R, G, B, A).
  #
  # Storage format: Raw bytes in R, G, B, A order
  # Memory usage: width × height × 4 bytes
  #
  # Features:
  # - Direct byte buffer access via `pix` method
  # - Sub-image support (shares underlying buffer)
  # - Stride support for flexible memory layouts
  #
  # Example:
  # ```
  # img = Image::RGBA8.new(Image.rect(0, 0, 640, 480))
  # img[10, 20] = Image::Color::RGBA8.new(255, 0, 0, 255)
  # pixel = img[10, 20] # Returns Color::RGBA8
  # ```
  class RGBA8
    include PixelBuffer(Color::RGBA8)

    @pix : Bytes
    @stride : Int32
    @rect : Rectangle

    def initialize(rect : Rectangle)
      w, h = rect.width, rect.height
      # Overflow-safe buffer allocation
      buffer_size = w.to_i64 * h.to_i64 * 4_i64
      raise ArgumentError.new("Image dimensions too large") if buffer_size > Int32::MAX

      @rect = rect
      @stride = w * 4
      @pix = Bytes.new(buffer_size.to_i32)
    end

    def initialize(@pix : Bytes, @stride : Int32, @rect : Rectangle)
    end

    def bounds : Rectangle
      @rect
    end

    def at(x : Int32, y : Int32) : Color::RGBA8
      return Color::RGBA8.new(0, 0, 0, 0) unless Point.new(x, y).in?(@rect)
      unsafe_at(x, y)
    end

    def unsafe_at(x : Int32, y : Int32) : Color::RGBA8
      i = pixel_offset(x, y)
      Color::RGBA8.new(@pix[i], @pix[i + 1], @pix[i + 2], @pix[i + 3])
    end

    def set(x : Int32, y : Int32, pixel : Color::RGBA8) : Nil
      return unless Point.new(x, y).in?(@rect)
      i = pixel_offset(x, y)
      @pix[i] = pixel.r
      @pix[i + 1] = pixel.g
      @pix[i + 2] = pixel.b
      @pix[i + 3] = pixel.a
    end

    # Direct access to underlying byte buffer
    def pix : Bytes
      @pix
    end

    # Stride in bytes (bytes per row, may be larger than width * 4 for sub-images)
    def stride : Int32
      @stride
    end

    # Returns a sub-image that shares the same byte buffer
    def sub_image(rect : Rectangle) : RGBA8
      rect = rect.intersect(@rect)
      return RGBA8.new(Rectangle.new(Point.new(0, 0), Point.new(0, 0))) if rect.empty?

      i = pixel_offset(rect.min.x, rect.min.y)
      RGBA8.new(@pix[i..], @stride, rect)
    end

    private def pixel_offset(x : Int32, y : Int32) : Int32
      dy = y - @rect.min.y
      dx = x - @rect.min.x
      (dy.to_i64 * @stride.to_i64 + dx.to_i64 * 4_i64).to_i32
    end
  end

  # NRGBA8 is an in-memory image storing Color::NRGBA8 pixels.
  #
  # Non-premultiplied alpha version of RGBA8. RGB values are independent of alpha.
  # Easier for color manipulation but less efficient for compositing than RGBA8.
  #
  # Storage format: Raw bytes in R, G, B, A order
  # Memory usage: width × height × 4 bytes
  #
  # Use cases:
  # - Color editing (adjust RGB without affecting transparency)
  # - Image formats that store non-premultiplied data (PNG)
  # - Interchange format between different alpha conventions
  #
  # Features:
  # - Direct byte buffer access via `pix` method
  # - Sub-image support (shares underlying buffer)
  # - Stride support for flexible memory layouts
  #
  # Example:
  # ```
  # img = Image::NRGBA8.new(Image.rect(0, 0, 640, 480))
  # img[10, 20] = Image::Color::NRGBA8.new(255, 0, 0, 128) # 50% transparent red
  # ```
  class NRGBA8
    include PixelBuffer(Color::NRGBA8)

    @pix : Bytes
    @stride : Int32
    @rect : Rectangle

    def initialize(rect : Rectangle)
      w, h = rect.width, rect.height
      # Overflow-safe buffer allocation
      buffer_size = w.to_i64 * h.to_i64 * 4_i64
      raise ArgumentError.new("Image dimensions too large") if buffer_size > Int32::MAX

      @rect = rect
      @stride = w * 4
      @pix = Bytes.new(buffer_size.to_i32)
    end

    def initialize(@pix : Bytes, @stride : Int32, @rect : Rectangle)
    end

    def bounds : Rectangle
      @rect
    end

    def at(x : Int32, y : Int32) : Color::NRGBA8
      return Color::NRGBA8.new(0, 0, 0, 0) unless Point.new(x, y).in?(@rect)
      unsafe_at(x, y)
    end

    def unsafe_at(x : Int32, y : Int32) : Color::NRGBA8
      i = pixel_offset(x, y)
      Color::NRGBA8.new(@pix[i], @pix[i + 1], @pix[i + 2], @pix[i + 3])
    end

    def set(x : Int32, y : Int32, pixel : Color::NRGBA8) : Nil
      return unless Point.new(x, y).in?(@rect)
      i = pixel_offset(x, y)
      @pix[i] = pixel.r
      @pix[i + 1] = pixel.g
      @pix[i + 2] = pixel.b
      @pix[i + 3] = pixel.a
    end

    # Direct access to underlying byte buffer
    def pix : Bytes
      @pix
    end

    # Stride in bytes (bytes per row)
    def stride : Int32
      @stride
    end

    # Returns a sub-image that shares the same byte buffer
    def sub_image(rect : Rectangle) : NRGBA8
      rect = rect.intersect(@rect)
      return NRGBA8.new(Rectangle.new(Point.new(0, 0), Point.new(0, 0))) if rect.empty?

      i = pixel_offset(rect.min.x, rect.min.y)
      NRGBA8.new(@pix[i..], @stride, rect)
    end

    private def pixel_offset(x : Int32, y : Int32) : Int32
      dy = y - @rect.min.y
      dx = x - @rect.min.x
      (dy.to_i64 * @stride.to_i64 + dx.to_i64 * 4_i64).to_i32
    end
  end

  # Gray8 is an in-memory image storing Color::Gray8 pixels.
  #
  # Optimized for grayscale images - uses 1 byte per pixel instead of 4.
  #
  # Storage format: Raw bytes, one byte per pixel (grayscale value)
  # Memory usage: width × height × 1 byte
  #
  # Features:
  # - Direct byte buffer access via `pix` method
  # - Sub-image support (shares underlying buffer)
  # - Stride support for flexible memory layouts
  #
  # Example:
  # ```
  # img = Image::Gray8.new(Image.rect(0, 0, 640, 480))
  # img[10, 20] = Image::Color::Gray8.new(128)
  # ```
  class Gray8
    include PixelBuffer(Color::Gray8)

    @pix : Bytes
    @stride : Int32
    @rect : Rectangle

    def initialize(rect : Rectangle)
      w, h = rect.width, rect.height
      # Overflow-safe buffer allocation
      buffer_size = w.to_i64 * h.to_i64
      raise ArgumentError.new("Image dimensions too large") if buffer_size > Int32::MAX

      @rect = rect
      @stride = w
      @pix = Bytes.new(buffer_size.to_i32)
    end

    def initialize(@pix : Bytes, @stride : Int32, @rect : Rectangle)
    end

    def bounds : Rectangle
      @rect
    end

    def at(x : Int32, y : Int32) : Color::Gray8
      return Color::Gray8.new(0) unless Point.new(x, y).in?(@rect)
      unsafe_at(x, y)
    end

    def unsafe_at(x : Int32, y : Int32) : Color::Gray8
      i = pixel_offset(x, y)
      Color::Gray8.new(@pix[i])
    end

    def set(x : Int32, y : Int32, pixel : Color::Gray8) : Nil
      return unless Point.new(x, y).in?(@rect)
      i = pixel_offset(x, y)
      @pix[i] = pixel.y
    end

    # Direct access to underlying byte buffer
    def pix : Bytes
      @pix
    end

    # Stride in bytes (bytes per row)
    def stride : Int32
      @stride
    end

    # Returns a sub-image that shares the same byte buffer
    def sub_image(rect : Rectangle) : Gray8
      rect = rect.intersect(@rect)
      return Gray8.new(Rectangle.new(Point.new(0, 0), Point.new(0, 0))) if rect.empty?

      i = pixel_offset(rect.min.x, rect.min.y)
      Gray8.new(@pix[i..], @stride, rect)
    end

    # Grayscale images are always fully opaque (no alpha channel)
    def opaque? : Bool
      true
    end

    private def pixel_offset(x : Int32, y : Int32) : Int32
      dy = y - @rect.min.y
      dx = x - @rect.min.x
      (dy.to_i64 * @stride.to_i64 + dx.to_i64).to_i32
    end
  end

  # RGBA16 is an in-memory image storing Color::RGBA16 pixels.
  #
  # Higher precision version of RGBA8 for professional imaging and HDR.
  # Uses 16 bits per channel (8 bytes per pixel: R, G, B, A).
  #
  # Storage format: Raw bytes in big-endian, R, G, B, A order (2 bytes each)
  # Memory usage: width × height × 8 bytes
  #
  # Use cases:
  # - Professional photography and image editing
  # - HDR (High Dynamic Range) images
  # - Reduced banding in gradients
  # - Precision for color transformations
  #
  # Features:
  # - Direct byte buffer access via `pix` method
  # - Sub-image support (shares underlying buffer)
  # - Stride support for flexible memory layouts
  #
  # Example:
  # ```
  # img = Image::RGBA16.new(Image.rect(0, 0, 640, 480))
  # img[10, 20] = Image::Color::RGBA16.new(65535, 0, 0, 65535)
  # ```
  class RGBA16
    include PixelBuffer(Color::RGBA16)

    @pix : Bytes
    @stride : Int32
    @rect : Rectangle

    def initialize(rect : Rectangle)
      w, h = rect.width, rect.height
      # Overflow-safe buffer allocation
      buffer_size = w.to_i64 * h.to_i64 * 8_i64
      raise ArgumentError.new("Image dimensions too large") if buffer_size > Int32::MAX

      @rect = rect
      @stride = w * 8
      @pix = Bytes.new(buffer_size.to_i32)
    end

    def initialize(@pix : Bytes, @stride : Int32, @rect : Rectangle)
    end

    def bounds : Rectangle
      @rect
    end

    def at(x : Int32, y : Int32) : Color::RGBA16
      return Color::RGBA16.new(0, 0, 0, 0) unless Point.new(x, y).in?(@rect)
      unsafe_at(x, y)
    end

    def unsafe_at(x : Int32, y : Int32) : Color::RGBA16
      i = pixel_offset(x, y)
      Color::RGBA16.new(
        (@pix[i].to_u16 << 8 | @pix[i + 1].to_u16),
        (@pix[i + 2].to_u16 << 8 | @pix[i + 3].to_u16),
        (@pix[i + 4].to_u16 << 8 | @pix[i + 5].to_u16),
        (@pix[i + 6].to_u16 << 8 | @pix[i + 7].to_u16)
      )
    end

    def set(x : Int32, y : Int32, pixel : Color::RGBA16) : Nil
      return unless Point.new(x, y).in?(@rect)
      i = pixel_offset(x, y)
      @pix[i] = (pixel.r >> 8).to_u8
      @pix[i + 1] = (pixel.r & 0xff).to_u8
      @pix[i + 2] = (pixel.g >> 8).to_u8
      @pix[i + 3] = (pixel.g & 0xff).to_u8
      @pix[i + 4] = (pixel.b >> 8).to_u8
      @pix[i + 5] = (pixel.b & 0xff).to_u8
      @pix[i + 6] = (pixel.a >> 8).to_u8
      @pix[i + 7] = (pixel.a & 0xff).to_u8
    end

    # Direct access to underlying byte buffer
    def pix : Bytes
      @pix
    end

    # Stride in bytes (bytes per row)
    def stride : Int32
      @stride
    end

    # Returns a sub-image that shares the same byte buffer
    def sub_image(rect : Rectangle) : RGBA16
      rect = rect.intersect(@rect)
      return RGBA16.new(Rectangle.new(Point.new(0, 0), Point.new(0, 0))) if rect.empty?

      i = pixel_offset(rect.min.x, rect.min.y)
      RGBA16.new(@pix[i..], @stride, rect)
    end

    private def pixel_offset(x : Int32, y : Int32) : Int32
      dy = y - @rect.min.y
      dx = x - @rect.min.x
      (dy.to_i64 * @stride.to_i64 + dx.to_i64 * 8_i64).to_i32
    end
  end

  # NRGBA16 is an in-memory image storing Color::NRGBA16 pixels.
  #
  # Non-premultiplied alpha version of RGBA16. Higher precision with independent alpha.
  # Uses 16 bits per channel (8 bytes per pixel: R, G, B, A).
  #
  # Storage format: Raw bytes in big-endian, R, G, B, A order (2 bytes each)
  # Memory usage: width × height × 8 bytes
  #
  # Use cases:
  # - Professional color editing with high precision
  # - HDR images with independent alpha channel
  # - Interchange format for high-bit-depth workflows
  #
  # Features:
  # - Direct byte buffer access via `pix` method
  # - Sub-image support (shares underlying buffer)
  # - Stride support for flexible memory layouts
  #
  # Example:
  # ```
  # img = Image::NRGBA16.new(Image.rect(0, 0, 640, 480))
  # img[10, 20] = Image::Color::NRGBA16.new(65535, 0, 0, 32768) # 50% transparent red
  # ```
  class NRGBA16
    include PixelBuffer(Color::NRGBA16)

    @pix : Bytes
    @stride : Int32
    @rect : Rectangle

    def initialize(rect : Rectangle)
      w, h = rect.width, rect.height
      # Overflow-safe buffer allocation
      buffer_size = w.to_i64 * h.to_i64 * 8_i64
      raise ArgumentError.new("Image dimensions too large") if buffer_size > Int32::MAX

      @rect = rect
      @stride = w * 8
      @pix = Bytes.new(buffer_size.to_i32)
    end

    def initialize(@pix : Bytes, @stride : Int32, @rect : Rectangle)
    end

    def bounds : Rectangle
      @rect
    end

    def at(x : Int32, y : Int32) : Color::NRGBA16
      return Color::NRGBA16.new(0, 0, 0, 0) unless Point.new(x, y).in?(@rect)
      unsafe_at(x, y)
    end

    def unsafe_at(x : Int32, y : Int32) : Color::NRGBA16
      i = pixel_offset(x, y)
      Color::NRGBA16.new(
        (@pix[i].to_u16 << 8 | @pix[i + 1].to_u16),
        (@pix[i + 2].to_u16 << 8 | @pix[i + 3].to_u16),
        (@pix[i + 4].to_u16 << 8 | @pix[i + 5].to_u16),
        (@pix[i + 6].to_u16 << 8 | @pix[i + 7].to_u16)
      )
    end

    def set(x : Int32, y : Int32, pixel : Color::NRGBA16) : Nil
      return unless Point.new(x, y).in?(@rect)
      i = pixel_offset(x, y)
      @pix[i] = (pixel.r >> 8).to_u8
      @pix[i + 1] = (pixel.r & 0xff).to_u8
      @pix[i + 2] = (pixel.g >> 8).to_u8
      @pix[i + 3] = (pixel.g & 0xff).to_u8
      @pix[i + 4] = (pixel.b >> 8).to_u8
      @pix[i + 5] = (pixel.b & 0xff).to_u8
      @pix[i + 6] = (pixel.a >> 8).to_u8
      @pix[i + 7] = (pixel.a & 0xff).to_u8
    end

    # Direct access to underlying byte buffer
    def pix : Bytes
      @pix
    end

    # Stride in bytes (bytes per row)
    def stride : Int32
      @stride
    end

    # Returns a sub-image that shares the same byte buffer
    def sub_image(rect : Rectangle) : NRGBA16
      rect = rect.intersect(@rect)
      return NRGBA16.new(Rectangle.new(Point.new(0, 0), Point.new(0, 0))) if rect.empty?

      i = pixel_offset(rect.min.x, rect.min.y)
      NRGBA16.new(@pix[i..], @stride, rect)
    end

    private def pixel_offset(x : Int32, y : Int32) : Int32
      dy = y - @rect.min.y
      dx = x - @rect.min.x
      (dy.to_i64 * @stride.to_i64 + dx.to_i64 * 8_i64).to_i32
    end
  end

  # Gray16 is an in-memory image storing Color::Gray16 pixels.
  #
  # Higher precision version of Gray8 for scientific imaging and smooth gradients.
  # Uses 16 bits per pixel (2 bytes).
  #
  # Storage format: Raw bytes in big-endian (2 bytes per pixel)
  # Memory usage: width × height × 2 bytes
  #
  # Use cases:
  # - Medical imaging (X-rays, MRI scans)
  # - Scientific visualization
  # - Astronomy images
  # - Smooth gradients without banding
  #
  # Features:
  # - Direct byte buffer access via `pix` method
  # - Sub-image support (shares underlying buffer)
  # - Stride support for flexible memory layouts
  #
  # Example:
  # ```
  # img = Image::Gray16.new(Image.rect(0, 0, 640, 480))
  # img[10, 20] = Image::Color::Gray16.new(32768)
  # ```
  class Gray16
    include PixelBuffer(Color::Gray16)

    @pix : Bytes
    @stride : Int32
    @rect : Rectangle

    def initialize(rect : Rectangle)
      w, h = rect.width, rect.height
      # Overflow-safe buffer allocation
      buffer_size = w.to_i64 * h.to_i64 * 2_i64
      raise ArgumentError.new("Image dimensions too large") if buffer_size > Int32::MAX

      @rect = rect
      @stride = w * 2
      @pix = Bytes.new(buffer_size.to_i32)
    end

    def initialize(@pix : Bytes, @stride : Int32, @rect : Rectangle)
    end

    def bounds : Rectangle
      @rect
    end

    def at(x : Int32, y : Int32) : Color::Gray16
      return Color::Gray16.new(0) unless Point.new(x, y).in?(@rect)
      unsafe_at(x, y)
    end

    def unsafe_at(x : Int32, y : Int32) : Color::Gray16
      i = pixel_offset(x, y)
      Color::Gray16.new(@pix[i].to_u16 << 8 | @pix[i + 1].to_u16)
    end

    def set(x : Int32, y : Int32, pixel : Color::Gray16) : Nil
      return unless Point.new(x, y).in?(@rect)
      i = pixel_offset(x, y)
      @pix[i] = (pixel.y >> 8).to_u8
      @pix[i + 1] = (pixel.y & 0xff).to_u8
    end

    # Direct access to underlying byte buffer
    def pix : Bytes
      @pix
    end

    # Stride in bytes (bytes per row)
    def stride : Int32
      @stride
    end

    # Returns a sub-image that shares the same byte buffer
    def sub_image(rect : Rectangle) : Gray16
      rect = rect.intersect(@rect)
      return Gray16.new(Rectangle.new(Point.new(0, 0), Point.new(0, 0))) if rect.empty?

      i = pixel_offset(rect.min.x, rect.min.y)
      Gray16.new(@pix[i..], @stride, rect)
    end

    # Grayscale images are always fully opaque (no alpha channel)
    def opaque? : Bool
      true
    end

    private def pixel_offset(x : Int32, y : Int32) : Int32
      dy = y - @rect.min.y
      dx = x - @rect.min.x
      (dy.to_i64 * @stride.to_i64 + dx.to_i64 * 2_i64).to_i32
    end
  end

  # Uniform represents an image where every pixel has the same color.
  #
  # This is a memory-efficient way to represent solid color images.
  # Uses O(1) memory regardless of dimensions - stores only one pixel value.
  #
  # Use cases:
  # - Solid backgrounds (white canvas, black bars)
  # - Testing with predictable values
  # - Compositing with solid colors
  #
  # The key benefit is polymorphism: code accepting PixelBuffer(T) works
  # with Uniform without special cases, while using minimal memory.
  #
  # Memory usage: sizeof(T) bytes (typically 4 bytes for RGBA8)
  #
  # Features:
  # - Constant O(1) memory usage
  # - Fast value access
  # - Polymorphic with memory-backed buffers
  #
  # Example:
  # ```
  # # 4 bytes instead of 8MB for 1920x1080 white background
  # white = Image::Uniform.new(Image::Color::RGBA8.new(255, 255, 255, 255), 1920, 1080)
  #
  # # Works anywhere PixelBuffer is expected
  # def composite(bg : PixelBuffer(Color::RGBA8), fg : PixelBuffer(Color::RGBA8))
  #   # bg can be Uniform or RGBA8 - no special handling needed
  # end
  # ```
  class Uniform(T)
    include PixelBuffer(T)

    @pixel : T
    @rect : Rectangle

    def initialize(@pixel : T, @rect : Rectangle)
    end

    def initialize(@pixel : T, width : Int32, height : Int32)
      @rect = Rectangle.new(Point.new(0, 0), Point.new(width, height))
    end

    def bounds : Rectangle
      @rect
    end

    def at(x : Int32, y : Int32) : T
      @pixel
    end

    def unsafe_at(x : Int32, y : Int32) : T
      @pixel
    end

    # Stride is 0 for uniform images (no memory buffer)
    def stride : Int32
      0
    end

    # Returns a sub-image view (new Uniform with intersected bounds)
    def sub_image(rect : Rectangle) : Uniform(T)
      rect = rect.intersect(@rect)
      return Uniform(T).new(@pixel, Rectangle.new(Point.new(0, 0), Point.new(0, 0))) if rect.empty?
      Uniform(T).new(@pixel, rect)
    end

    def set(x : Int32, y : Int32, pixel : T) : Nil
      # No-op for uniform buffers
    end

    # Reports whether the image is fully opaque.
    # For uniform images, check if the single pixel is opaque.
    # Uses duck typing - if pixel responds to `a`, check its alpha value.
    def opaque? : Bool
      {% if T.has_method?(:a) %}
        # Pixel type has alpha channel - check if it's fully opaque
        # For 8-bit: alpha == 255, for 16-bit: alpha == 65535
        alpha = @pixel.a
        if alpha.is_a?(UInt8)
          alpha == 255
        elsif alpha.is_a?(UInt16)
          alpha == 65535
        else
          false
        end
      {% else %}
        # No alpha channel means fully opaque
        true
      {% end %}
    end
  end
end
