# Common foundation types for Crystal's image ecosystem.
module Image
  VERSION = {{ `shards version "#{__DIR__}"`.chomp.stringify.downcase }}

  # Creates a rectangle from coordinates, automatically ensuring min < max
  def self.rect(x0 : Int32, y0 : Int32, x1 : Int32, y1 : Int32) : Rectangle
    x0, x1 = x1, x0 if x0 > x1
    y0, y1 = y1, y0 if y0 > y1
    Rectangle.new(Point.new(x0, y0), Point.new(x1, y1))
  end

  # Creates a point from x and y coordinates
  def self.point(x : Int32, y : Int32) : Point
    Point.new(x, y)
  end

  # Creates a new RGBA8 image (8-bit RGBA with premultiplied alpha)
  def self.rgba(width : Int32, height : Int32) : RGBA8
    RGBA8.new(rect(0, 0, width, height))
  end

  # Creates a new NRGBA8 image (8-bit RGBA with non-premultiplied alpha)
  def self.nrgba(width : Int32, height : Int32) : NRGBA8
    NRGBA8.new(rect(0, 0, width, height))
  end

  # Creates a new Gray8 image (8-bit grayscale)
  def self.gray(width : Int32, height : Int32) : Gray8
    Gray8.new(rect(0, 0, width, height))
  end

  # Creates a new RGBA16 image (16-bit RGBA with premultiplied alpha)
  def self.rgba16(width : Int32, height : Int32) : RGBA16
    RGBA16.new(rect(0, 0, width, height))
  end

  # Creates a new NRGBA16 image (16-bit RGBA with non-premultiplied alpha)
  def self.nrgba16(width : Int32, height : Int32) : NRGBA16
    NRGBA16.new(rect(0, 0, width, height))
  end

  # Creates a new Gray16 image (16-bit grayscale)
  def self.gray16(width : Int32, height : Int32) : Gray16
    Gray16.new(rect(0, 0, width, height))
  end

  # Creates a new Uniform image with a solid color (memory-efficient, O(1) storage)
  def self.uniform(pixel : T, width : Int32, height : Int32) : Uniform(T) forall T
    Uniform(T).new(pixel, width, height)
  end
end

require "./image/geom.cr"
require "./image/colors.cr"
require "./image/buffer.cr"
require "./image/images.cr"
