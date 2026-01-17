module Image
  # Image Foundation - Color Types
  #
  # This module provides standard color and pixel value types for the Crystal image ecosystem.
  #
  # Design principles:
  # - Value types (structs) for zero-cost abstraction
  # - Explicit semantics (premultiplied vs non-premultiplied alpha)
  # - Clear bit depth (8-bit vs 16-bit)
  # - RGB values implicitly use sRGB color space
  module Color
    # Factory method for creating RGBA8 colors
    def self.rgba(r : UInt8, g : UInt8, b : UInt8, a : UInt8 = 255_u8) : RGBA8
      RGBA8.new(r, g, b, a)
    end

    # Factory method for creating NRGBA8 colors
    def self.nrgba(r : UInt8, g : UInt8, b : UInt8, a : UInt8 = 255_u8) : NRGBA8
      NRGBA8.new(r, g, b, a)
    end

    # Factory method for creating RGB8 colors
    def self.rgb(r : UInt8, g : UInt8, b : UInt8) : RGB8
      RGB8.new(r, g, b)
    end

    # Factory method for creating Gray8 colors
    def self.gray(y : UInt8) : Gray8
      Gray8.new(y)
    end

    # Factory method for creating Alpha8 values
    def self.alpha(a : UInt8) : Alpha8
      Alpha8.new(a)
    end

    # Factory method for creating RGBA16 colors
    def self.rgba16(r : UInt16, g : UInt16, b : UInt16, a : UInt16 = 65535_u16) : RGBA16
      RGBA16.new(r, g, b, a)
    end

    # Factory method for creating NRGBA16 colors
    def self.nrgba16(r : UInt16, g : UInt16, b : UInt16, a : UInt16 = 65535_u16) : NRGBA16
      NRGBA16.new(r, g, b, a)
    end

    # Factory method for creating RGB16 colors
    def self.rgb16(r : UInt16, g : UInt16, b : UInt16) : RGB16
      RGB16.new(r, g, b)
    end

    # Factory method for creating Gray16 colors
    def self.gray16(y : UInt16) : Gray16
      Gray16.new(y)
    end

    # Factory method for creating Alpha16 values
    def self.alpha16(a : UInt16) : Alpha16
      Alpha16.new(a)
    end

    # Factory method for creating YCbCr8 colors
    def self.ycbcr(y : UInt8, cb : UInt8, cr : UInt8) : YCbCr8
      YCbCr8.new(y, cb, cr)
    end

    # Factory method for creating NYCbCrA8 colors
    def self.nycbcra(y : UInt8, cb : UInt8, cr : UInt8, a : UInt8) : NYCbCrA8
      NYCbCrA8.new(y, cb, cr, a)
    end

    # Factory method for creating CMYK8 colors
    def self.cmyk(c : UInt8, m : UInt8, y : UInt8, k : UInt8) : CMYK8
      CMYK8.new(c, m, y, k)
    end

    # Factory method for creating HSL colors
    def self.hsl(h : Float64, s : Float64, l : Float64) : HSL
      HSL.new(h, s, l)
    end

    # Factory method for creating HSV colors
    def self.hsv(h : Float64, s : Float64, v : Float64) : HSV
      HSV.new(h, s, v)
    end

    # Factory method for creating LAB colors
    def self.lab(l : Float64, a : Float64, b : Float64) : LAB
      LAB.new(l, a, b)
    end

    # ============================================================================
    # 8-bit Color Types
    # ============================================================================

    # RGBA8 represents an 8-bit RGBA color with premultiplied alpha.
    #
    # Premultiplied alpha means the RGB values have been multiplied by the alpha value.
    # This is the preferred format for compositing operations as it's more efficient
    # and avoids rounding errors.
    #
    # Valid range: 0 <= r,g,b <= a <= 255
    #
    # RGB values are in sRGB color space (standard for most displays and images).
    #
    # Memory layout: 4 bytes (r, g, b, a)
    #
    # Example:
    # ```
    # # Fully opaque red
    # red = Image::Color::RGBA8.new(255, 0, 0, 255)
    #
    # # 50% transparent red (premultiplied)
    # semi_red = Image::Color::RGBA8.new(128, 0, 0, 128)
    # ```
    struct RGBA8
      property r : UInt8
      property g : UInt8
      property b : UInt8
      property a : UInt8

      def initialize(@r, @g, @b, @a = 255_u8)
      end

      def fully_opaque? : Bool
        a == 255
      end
    end

    # NRGBA8 represents an 8-bit RGBA color with non-premultiplied alpha.
    #
    # Non-premultiplied (also called "straight" or "unassociated") alpha means
    # the RGB values are independent of the alpha value.
    #
    # This format is easier to work with for color manipulation (adjusting RGB
    # without affecting transparency), but less efficient for compositing.
    #
    # Valid range: 0 <= r,g,b <= 255, 0 <= a <= 255 (independent)
    #
    # RGB values are in sRGB color space.
    #
    # Memory layout: 4 bytes (r, g, b, a)
    #
    # Example:
    # ```
    # # Fully opaque red
    # red = Image::Color::NRGBA8.new(255, 0, 0, 255)
    #
    # # 50% transparent red (non-premultiplied - RGB stays at full intensity)
    # semi_red = Image::Color::NRGBA8.new(255, 0, 0, 128)
    # ```
    struct NRGBA8
      property r : UInt8
      property g : UInt8
      property b : UInt8
      property a : UInt8

      def initialize(@r, @g, @b, @a = 255_u8)
      end

      def fully_opaque? : Bool
        a == 255
      end
    end

    # RGB8 represents an 8-bit RGB color without alpha channel.
    #
    # Use this when transparency is not needed. It's more memory-efficient
    # than RGBA8 (3 bytes vs 4 bytes per pixel).
    #
    # RGB values are in sRGB color space.
    #
    # Memory layout: 3 bytes (r, g, b)
    #
    # Example:
    # ```
    # red = Image::Color::RGB8.new(255, 0, 0)
    # green = Image::Color::RGB8.new(0, 255, 0)
    # blue = Image::Color::RGB8.new(0, 0, 255)
    # ```
    struct RGB8
      property r : UInt8
      property g : UInt8
      property b : UInt8

      def initialize(@r, @g, @b)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # Gray8 represents an 8-bit grayscale value.
    #
    # Grayscale images use a single channel representing luminance (brightness).
    # This is much more memory-efficient than RGB for black-and-white images.
    #
    # Value range: 0 (black) to 255 (white)
    #
    # Memory layout: 1 byte (y)
    #
    # Example:
    # ```
    # black = Image::Color::Gray8.new(0)
    # mid_gray = Image::Color::Gray8.new(128)
    # white = Image::Color::Gray8.new(255)
    # ```
    struct Gray8
      property y : UInt8

      def initialize(@y)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # Alpha8 represents an 8-bit alpha (transparency) value only.
    #
    # Used for alpha masks and transparency maps where only the opacity
    # matters, not the color.
    #
    # Value range: 0 (fully transparent) to 255 (fully opaque)
    #
    # Memory layout: 1 byte (a)
    #
    # Example:
    # ```
    # transparent = Image::Color::Alpha8.new(0)
    # semi_transparent = Image::Color::Alpha8.new(128)
    # opaque = Image::Color::Alpha8.new(255)
    # ```
    struct Alpha8
      property a : UInt8

      def initialize(@a)
      end

      def fully_opaque? : Bool
        a == 255
      end
    end

    # ============================================================================
    # 16-bit Color Types
    # ============================================================================

    # RGBA16 represents a 16-bit RGBA color with premultiplied alpha.
    #
    # Higher precision version of RGBA8. Use when you need:
    # - Higher color depth (HDR images, professional photography)
    # - Reduced banding in gradients
    # - Precision for color transformations
    #
    # Valid range: 0 <= r,g,b <= a <= 65535
    #
    # RGB values are in sRGB color space.
    #
    # Memory layout: 8 bytes (r, g, b, a as UInt16)
    #
    # Example:
    # ```
    # red = Image::Color::RGBA16.new(65535, 0, 0, 65535)
    # ```
    struct RGBA16
      property r : UInt16
      property g : UInt16
      property b : UInt16
      property a : UInt16

      def initialize(@r, @g, @b, @a = 65535_u16)
      end

      def fully_opaque? : Bool
        a == 65535
      end
    end

    # NRGBA16 represents a 16-bit RGBA color with non-premultiplied alpha.
    #
    # Higher precision version of NRGBA8.
    #
    # Valid range: 0 <= r,g,b <= 65535, 0 <= a <= 65535 (independent)
    #
    # RGB values are in sRGB color space.
    #
    # Memory layout: 8 bytes (r, g, b, a as UInt16)
    struct NRGBA16
      property r : UInt16
      property g : UInt16
      property b : UInt16
      property a : UInt16

      def initialize(@r, @g, @b, @a = 65535_u16)
      end

      def fully_opaque? : Bool
        a == 65535
      end
    end

    # RGB16 represents a 16-bit RGB color without alpha channel.
    #
    # Higher precision version of RGB8.
    #
    # RGB values are in sRGB color space.
    #
    # Memory layout: 6 bytes (r, g, b as UInt16)
    struct RGB16
      property r : UInt16
      property g : UInt16
      property b : UInt16

      def initialize(@r, @g, @b)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # Gray16 represents a 16-bit grayscale value.
    #
    # Higher precision version of Gray8. Use for:
    # - Medical imaging
    # - Scientific visualization
    # - High dynamic range grayscale images
    #
    # Value range: 0 (black) to 65535 (white)
    #
    # Memory layout: 2 bytes (y as UInt16)
    struct Gray16
      property y : UInt16

      def initialize(@y)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # Alpha16 represents a 16-bit alpha (transparency) value only.
    #
    # Higher precision version of Alpha8.
    #
    # Value range: 0 (fully transparent) to 65535 (fully opaque)
    #
    # Memory layout: 2 bytes (a as UInt16)
    struct Alpha16
      property a : UInt16

      def initialize(@a)
      end

      def fully_opaque? : Bool
        a == 65535
      end
    end

    # ============================================================================
    # Alternative Color Spaces
    # ============================================================================

    # YCbCr8 represents a color in the Y'CbCr color space (8-bit, fully opaque).
    #
    # Y'CbCr separates luminance (Y') from chrominance (Cb, Cr). This is the
    # color space used by JPEG compression and most video codecs.
    #
    # Components:
    # - Y (luma): Brightness information (0-255)
    # - Cb (blue-difference chroma): Blue chrominance (0-255, 128 is neutral)
    # - Cr (red-difference chroma): Red chrominance (0-255, 128 is neutral)
    #
    # This format allows chroma subsampling (reducing color resolution while
    # keeping full brightness resolution), which is why it's efficient for
    # compression.
    #
    # Memory layout: 3 bytes (y, cb, cr)
    #
    # Example:
    # ```
    # # Neutral gray (no color)
    # gray = Image::Color::YCbCr8.new(128, 128, 128)
    # ```
    struct YCbCr8
      property y : UInt8
      property cb : UInt8
      property cr : UInt8

      def initialize(@y, @cb, @cr)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # NYCbCrA8 represents a Y'CbCr color with non-premultiplied alpha (8-bit).
    #
    # Same as YCbCr8 but with an alpha channel for transparency.
    #
    # Memory layout: 4 bytes (y, cb, cr, a)
    struct NYCbCrA8
      property y : UInt8
      property cb : UInt8
      property cr : UInt8
      property a : UInt8

      def initialize(@y, @cb, @cr, @a)
      end

      def fully_opaque? : Bool
        a == 255
      end
    end

    # CMYK8 represents a color in the CMYK color space (8-bit, fully opaque).
    #
    # CMYK is the color model used in color printing. It's a subtractive color
    # model (unlike RGB which is additive).
    #
    # Components:
    # - C (cyan): 0-255 (0 = no cyan, 255 = full cyan)
    # - M (magenta): 0-255
    # - Y (yellow): 0-255
    # - K (key/black): 0-255
    #
    # Use this when working with print-ready images or converting to/from
    # print formats.
    #
    # Memory layout: 4 bytes (c, m, y, k)
    #
    # Example:
    # ```
    # # Pure cyan
    # cyan = Image::Color::CMYK8.new(255, 0, 0, 0)
    #
    # # Pure black
    # black = Image::Color::CMYK8.new(0, 0, 0, 255)
    # ```
    struct CMYK8
      property c : UInt8
      property m : UInt8
      property y : UInt8
      property k : UInt8

      def initialize(@c, @m, @y, @k)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # HSL represents a color in the HSL (Hue, Saturation, Lightness) color space.
    #
    # HSL is a cylindrical color model that's more intuitive for humans than RGB.
    # It's useful for color manipulation (adjusting brightness, saturation, hue rotation).
    #
    # Components:
    # - H (hue): 0-360 degrees (0=red, 120=green, 240=blue, 360=red again)
    # - S (saturation): 0.0-1.0 (0=gray, 1=fully saturated color)
    # - L (lightness): 0.0-1.0 (0=black, 0.5=pure color, 1=white)
    #
    # Memory layout: 24 bytes (3 Float64 values)
    #
    # Example:
    # ```
    # # Pure red
    # red = Image::Color::HSL.new(0.0, 1.0, 0.5)
    #
    # # Pure green
    # green = Image::Color::HSL.new(120.0, 1.0, 0.5)
    #
    # # Desaturated blue (grayish blue)
    # gray_blue = Image::Color::HSL.new(240.0, 0.3, 0.5)
    # ```
    struct HSL
      property h : Float64
      property s : Float64
      property l : Float64

      def initialize(@h, @s, @l)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # HSV represents a color in the HSV (Hue, Saturation, Value) color space.
    #
    # HSV is similar to HSL but uses "value" (brightness) instead of "lightness".
    # It's commonly used in color pickers and image editing software.
    #
    # Components:
    # - H (hue): 0-360 degrees (same as HSL)
    # - S (saturation): 0.0-1.0 (0=gray, 1=fully saturated)
    # - V (value/brightness): 0.0-1.0 (0=black, 1=bright color)
    #
    # Difference from HSL: In HSV, full saturation + full value = pure color.
    # In HSL, full saturation + 50% lightness = pure color.
    #
    # Memory layout: 24 bytes (3 Float64 values)
    #
    # Example:
    # ```
    # # Pure red
    # red = Image::Color::HSV.new(0.0, 1.0, 1.0)
    #
    # # Dark red (low value)
    # dark_red = Image::Color::HSV.new(0.0, 1.0, 0.3)
    # ```
    struct HSV
      property h : Float64
      property s : Float64
      property v : Float64

      def initialize(@h, @s, @v)
      end

      def fully_opaque? : Bool
        true
      end
    end

    # LAB represents a color in the CIELAB color space.
    #
    # LAB is a perceptually uniform color space, meaning that the same amount
    # of numerical change corresponds to roughly the same amount of visually
    # perceived change. This makes it ideal for:
    # - Color difference calculations
    # - Perceptual color blending
    # - Color correction and grading
    #
    # Components:
    # - L (lightness): 0-100 (0=black, 100=white)
    # - A (green-red axis): -128 to 127 (negative=green, positive=red)
    # - B (blue-yellow axis): -128 to 127 (negative=blue, positive=yellow)
    #
    # Memory layout: 24 bytes (3 Float64 values)
    #
    # Example:
    # ```
    # # Mid gray (neutral)
    # gray = Image::Color::LAB.new(50.0, 0.0, 0.0)
    #
    # # Bright red
    # red = Image::Color::LAB.new(53.0, 80.0, 67.0)
    # ```
    struct LAB
      property l : Float64
      property a : Float64
      property b : Float64

      def initialize(@l, @a, @b)
      end

      def fully_opaque? : Bool
        true
      end
    end
  end
end
