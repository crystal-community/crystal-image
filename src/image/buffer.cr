module Image
  # ============================================================================
  # Pixel Buffer Interface
  # ============================================================================

  # PixelBuffer represents a finite rectangular grid of pixels.
  #
  # This is the core interface that all image types implement. It provides
  # a uniform way to access and modify pixels regardless of the underlying
  # storage mechanism.
  #
  # Type parameter T specifies the pixel type (Color::RGBA8, Color::Gray8, etc.)
  #
  # Key concepts:
  # - Bounds define the valid coordinate range (may not start at 0,0)
  # - Coordinates outside bounds return default values (no exceptions)
  # - The pixel at (x,y) represents the grid square from (x,y) to (x+1,y+1)
  #
  # Implementations:
  # - Slice-based: RGBA8, Gray8 (most common - pixels stored in memory)
  # - Procedural: Uniform (computed on-the-fly, no storage)
  # - Custom: Libraries can implement their own
  #
  # Example iteration:
  # ```
  # b = img.bounds
  # b.min.y.upto(b.max.y - 1) do |y|
  #   b.min.x.upto(b.max.x - 1) do |x|
  #     pixel = img[x, y]
  #     # process pixel
  #   end
  # end
  # ```
  module PixelBuffer(T)
    # Returns the rectangular bounds where pixels are defined
    abstract def bounds : Rectangle

    # Returns the pixel at (x, y), or default value if out of bounds
    abstract def at(x : Int32, y : Int32) : T

    # Sets the pixel at (x, y), no-op if out of bounds
    abstract def set(x : Int32, y : Int32, pixel : T) : Nil

    # Returns the pixel at (x, y) without bounds checking.
    # undefined behavior if out of bounds.
    abstract def unsafe_at(x : Int32, y : Int32) : T

    # Reports whether the image is fully opaque (no transparency).
    #
    # Iterates over all pixels and checks if they are fully opaque.
    # Short-circuits on the first non-opaque pixel.
    def opaque? : Bool
      each_pixel do |pixel|
        return false unless pixel.fully_opaque?
      end
      true
    end

    # Alias for at(x, y)
    def [](x : Int32, y : Int32) : T
      at(x, y)
    end

    # Returns a sub-image view shared with this buffer
    abstract def sub_image(rect : Rectangle)

    # Alias for set(x, y, pixel)
    def []=(x : Int32, y : Int32, pixel : T) : Nil
      set(x, y, pixel)
    end

    # Returns a sub-image view defined by x and y ranges.
    #
    # Example:
    # ```
    # sub = img[10..20, 5...15]
    # ```
    def [](x_range : Range(Int32?, Int32?), y_range : Range(Int32?, Int32?))
      min_x = (x_range.begin || bounds.min.x)
      end_x = x_range.end
      max_x = if end_x.nil?
                bounds.max.x
              else
                x_range.exclusive? ? end_x : end_x + 1
              end

      min_y = (y_range.begin || bounds.min.y)
      end_y = y_range.end
      max_y = if end_y.nil?
                bounds.max.y
              else
                y_range.exclusive? ? end_y : end_y + 1
              end

      sub_image(Rectangle.new(Point.new(min_x, min_y), Point.new(max_x, max_y)))
    end

    # Yields each pixel and its coordinates to the block
    def each_pixel(& : T, Int32, Int32 ->) : Nil
      b = bounds
      b.min.y.upto(b.max.y - 1) do |y|
        b.min.x.upto(b.max.x - 1) do |x|
          yield unsafe_at(x, y), x, y
        end
      end
    end

    # Modifies pixels in-place by yielding current pixel and setting the result
    def map!(& : T -> T) : Nil
      b = bounds
      b.min.y.upto(b.max.y - 1) do |y|
        b.min.x.upto(b.max.x - 1) do |x|
          set(x, y, yield unsafe_at(x, y))
        end
      end
    end

    # Fills the entire buffer (or view) with a solid color
    def fill(color : T) : Nil
      b = bounds
      b.min.y.upto(b.max.y - 1) do |y|
        b.min.x.upto(b.max.x - 1) do |x|
          set(x, y, color)
        end
      end
    end

    # Width of the buffer
    def width : Int32
      bounds.width
    end

    # Height of the buffer
    def height : Int32
      bounds.height
    end

    # Stride (bytes per row) of the buffer
    abstract def stride : Int32
  end
end
