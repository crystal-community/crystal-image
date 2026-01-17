module Image
  # ============================================================================
  # Geometry Types
  # ============================================================================
  # Point represents a 2D coordinate on the integer grid.
  #
  # Points specify positions in images and rectangles. The coordinate system
  # follows standard image conventions: X increases to the right, Y increases
  # downward (origin at top-left).
  #
  # Points are value types (structs) and support arithmetic operations for
  # easy coordinate manipulation. They're used throughout the image API for
  # positioning, offsets, and size calculations.
  #
  # Arithmetic operations:
  # - Addition/subtraction: Translate coordinates
  # - Multiplication/division: Scale coordinates
  # - in?(rect): Test if point is inside rectangle
  #
  # Memory layout: 8 bytes (2 Int32 values)
  #
  # Example:
  # ```
  # origin = Image::Point.new(0, 0)
  # offset = Image::Point.new(10, 20)
  # position = origin + offset # Point.new(10, 20)
  #
  # rect = Image.rect(0, 0, 100, 100)
  # position.in?(rect) # true
  # ```
  struct Point
    getter x : Int32
    getter y : Int32

    def initialize(@x, @y)
    end

    def +(other : Point) : Point
      Point.new(x + other.x, y + other.y)
    end

    def -(other : Point) : Point
      Point.new(x - other.x, y - other.y)
    end

    def *(other : Point) : Point
      Point.new(x * other.x, y * other.y)
    end

    def /(other : Point) : Point
      Point.new(x // other.x, y // other.y)
    end

    # Check if point is inside rectangle (max bounds are exclusive)
    def in?(rect : Rectangle) : Bool
      rect.min.x <= x && x < rect.max.x &&
        rect.min.y <= y && y < rect.max.y
    end
  end

  # Rectangle represents an axis-aligned rectangular region.
  #
  # Rectangles define regions in images using two points:
  # - min: Top-left corner (inclusive)
  # - max: Bottom-right corner (exclusive)
  #
  # The half-open interval [min, max) means a pixel at (x, y) is inside the
  # rectangle if min.x <= x < max.x and min.y <= y < max.y.
  #
  # Rectangles are value types (structs) and support:
  # - Translation: rect + point, rect - point
  # - Inset/outset: rect.inset(n)
  # - Set operations: intersect, union
  # - Queries: empty?, overlaps?, in?
  #
  # Empty rectangles (where min >= max) are valid and represent zero area.
  # Many operations preserve or return empty rectangles as appropriate.
  #
  # Memory layout: 16 bytes (2 Point values)
  #
  # Example:
  # ```
  # # Create 100x100 rectangle at origin
  # rect = Image.rect(0, 0, 100, 100)
  # rect.width  # 100
  # rect.height # 100
  #
  # # Move rectangle
  # moved = rect + Image::Point.new(50, 50)
  #
  # # Shrink by 10 pixels on all sides
  # inset = rect.inset(10) # rect(10, 10, 90, 90)
  #
  # # Find overlap between two rectangles
  # r1 = Image.rect(0, 0, 100, 100)
  # r2 = Image.rect(50, 50, 150, 150)
  # overlap = r1.intersect(r2) # rect(50, 50, 100, 100)
  # ```
  struct Rectangle
    getter min : Point
    getter max : Point

    def initialize(@min, @max)
    end

    def width : Int32
      max.x - min.x
    end

    def height : Int32
      max.y - min.y
    end

    def size : Point
      Point.new(width, height)
    end

    def empty? : Bool
      min.x >= max.x || min.y >= max.y
    end

    def +(other : Point) : Rectangle
      Rectangle.new(min + other, max + other)
    end

    def -(other : Point) : Rectangle
      Rectangle.new(min - other, max - other)
    end

    # Inset rectangle by n pixels on all sides
    # Positive n shrinks, negative n expands
    def inset(n : Int32) : Rectangle
      new_min_x = min.x
      new_min_y = min.y
      new_max_x = max.x
      new_max_y = max.y

      if width < 2 * n
        new_min_x = (min.x + max.x) // 2
        new_max_x = new_min_x
      else
        new_min_x += n
        new_max_x -= n
      end

      if height < 2 * n
        new_min_y = (min.y + max.y) // 2
        new_max_y = new_min_y
      else
        new_min_y += n
        new_max_y -= n
      end

      Rectangle.new(Point.new(new_min_x, new_min_y), Point.new(new_max_x, new_max_y))
    end

    # Intersection of two rectangles
    def intersect(other : Rectangle) : Rectangle
      new_min_x = {min.x, other.min.x}.max
      new_min_y = {min.y, other.min.y}.max
      new_max_x = {max.x, other.max.x}.min
      new_max_y = {max.y, other.max.y}.min

      rect = Rectangle.new(Point.new(new_min_x, new_min_y), Point.new(new_max_x, new_max_y))
      rect.empty? ? Rectangle.new(Point.new(0, 0), Point.new(0, 0)) : rect
    end

    # Union (bounding box) of two rectangles
    def union(other : Rectangle) : Rectangle
      return other if empty?
      return self if other.empty?

      new_min_x = {min.x, other.min.x}.min
      new_min_y = {min.y, other.min.y}.min
      new_max_x = {max.x, other.max.x}.max
      new_max_y = {max.y, other.max.y}.max

      Rectangle.new(Point.new(new_min_x, new_min_y), Point.new(new_max_x, new_max_y))
    end

    # Check if rectangles overlap
    def overlaps?(other : Rectangle) : Bool
      !empty? && !other.empty? &&
        min.x < other.max.x && other.min.x < max.x &&
        min.y < other.max.y && other.min.y < max.y
    end

    # Check if this rectangle is contained in other
    def in?(other : Rectangle) : Bool
      return true if empty?
      other.min.x <= min.x && max.x <= other.max.x &&
        other.min.y <= min.y && max.y <= other.max.y
    end

    # Ensure min < max (swap if needed)
    def canon : Rectangle
      new_min_x, new_max_x = max.x < min.x ? {max.x, min.x} : {min.x, max.x}
      new_min_y, new_max_y = max.y < min.y ? {max.y, min.y} : {min.y, max.y}
      Rectangle.new(Point.new(new_min_x, new_min_y), Point.new(new_max_x, new_max_y))
    end
  end
end
