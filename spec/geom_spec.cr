require "./spec_helper"

describe Image::Point do
  describe "#initialize" do
    it "creates a point with x and y coordinates" do
      point = Image::Point.new(10, 20)
      point.x.should eq(10)
      point.y.should eq(20)
    end
  end

  describe "#+" do
    it "adds two points" do
      p1 = Image::Point.new(10, 20)
      p2 = Image::Point.new(5, 15)
      result = p1 + p2
      result.x.should eq(15)
      result.y.should eq(35)
    end
  end

  describe "#-" do
    it "subtracts two points" do
      p1 = Image::Point.new(10, 20)
      p2 = Image::Point.new(5, 15)
      result = p1 - p2
      result.x.should eq(5)
      result.y.should eq(5)
    end
  end

  describe "#*" do
    it "multiplies two points" do
      p1 = Image::Point.new(10, 20)
      p2 = Image::Point.new(2, 3)
      result = p1 * p2
      result.x.should eq(20)
      result.y.should eq(60)
    end
  end

  describe "#/" do
    it "divides two points" do
      p1 = Image::Point.new(10, 20)
      p2 = Image::Point.new(2, 4)
      result = p1 / p2
      result.x.should eq(5)
      result.y.should eq(5)
    end
  end

  describe "#in?" do
    it "returns true when point is inside rectangle" do
      point = Image::Point.new(50, 50)
      rect = Image.rect(0, 0, 100, 100)
      point.in?(rect).should be_true
    end

    it "returns false when point is outside rectangle" do
      point = Image::Point.new(150, 50)
      rect = Image.rect(0, 0, 100, 100)
      point.in?(rect).should be_false
    end

    it "returns false when point is on max boundary (exclusive)" do
      point = Image::Point.new(100, 100)
      rect = Image.rect(0, 0, 100, 100)
      point.in?(rect).should be_false
    end

    it "returns true when point is on min boundary (inclusive)" do
      point = Image::Point.new(0, 0)
      rect = Image.rect(0, 0, 100, 100)
      point.in?(rect).should be_true
    end
  end
end

describe Image::Rectangle do
  describe "#initialize" do
    it "creates a rectangle with min and max points" do
      rect = Image::Rectangle.new(Image::Point.new(0, 0), Image::Point.new(100, 100))
      rect.min.x.should eq(0)
      rect.min.y.should eq(0)
      rect.max.x.should eq(100)
      rect.max.y.should eq(100)
    end
  end

  describe "#width" do
    it "returns the width of the rectangle" do
      rect = Image.rect(10, 20, 110, 120)
      rect.width.should eq(100)
    end
  end

  describe "#height" do
    it "returns the height of the rectangle" do
      rect = Image.rect(10, 20, 110, 120)
      rect.height.should eq(100)
    end
  end

  describe "#size" do
    it "returns the size as a point" do
      rect = Image.rect(10, 20, 110, 120)
      size = rect.size
      size.x.should eq(100)
      size.y.should eq(100)
    end
  end

  describe "#empty?" do
    it "returns true for empty rectangle" do
      rect = Image::Rectangle.new(Image::Point.new(10, 10), Image::Point.new(10, 10))
      rect.empty?.should be_true
    end

    it "returns false for non-empty rectangle" do
      rect = Image.rect(0, 0, 100, 100)
      rect.empty?.should be_false
    end
  end

  describe "#+" do
    it "translates rectangle by point" do
      rect = Image.rect(0, 0, 100, 100)
      moved = rect + Image::Point.new(50, 50)
      moved.min.x.should eq(50)
      moved.min.y.should eq(50)
      moved.max.x.should eq(150)
      moved.max.y.should eq(150)
    end
  end

  describe "#-" do
    it "translates rectangle by negative point" do
      rect = Image.rect(50, 50, 150, 150)
      moved = rect - Image::Point.new(50, 50)
      moved.min.x.should eq(0)
      moved.min.y.should eq(0)
      moved.max.x.should eq(100)
      moved.max.y.should eq(100)
    end
  end

  describe "#inset" do
    it "shrinks rectangle by positive inset" do
      rect = Image.rect(0, 0, 100, 100)
      inset = rect.inset(10)
      inset.min.x.should eq(10)
      inset.min.y.should eq(10)
      inset.max.x.should eq(90)
      inset.max.y.should eq(90)
    end

    it "expands rectangle by negative inset" do
      rect = Image.rect(10, 10, 90, 90)
      expanded = rect.inset(-10)
      expanded.min.x.should eq(0)
      expanded.min.y.should eq(0)
      expanded.max.x.should eq(100)
      expanded.max.y.should eq(100)
    end

    it "handles inset larger than dimensions" do
      rect = Image.rect(0, 0, 10, 10)
      inset = rect.inset(20)
      inset.min.x.should eq(5)
      inset.min.y.should eq(5)
      inset.max.x.should eq(5)
      inset.max.y.should eq(5)
    end
  end

  describe "#intersect" do
    it "returns intersection of overlapping rectangles" do
      r1 = Image.rect(0, 0, 100, 100)
      r2 = Image.rect(50, 50, 150, 150)
      intersection = r1.intersect(r2)
      intersection.min.x.should eq(50)
      intersection.min.y.should eq(50)
      intersection.max.x.should eq(100)
      intersection.max.y.should eq(100)
    end

    it "returns empty rectangle for non-overlapping rectangles" do
      r1 = Image.rect(0, 0, 50, 50)
      r2 = Image.rect(100, 100, 150, 150)
      intersection = r1.intersect(r2)
      intersection.empty?.should be_true
    end
  end

  describe "#union" do
    it "returns bounding box of two rectangles" do
      r1 = Image.rect(0, 0, 50, 50)
      r2 = Image.rect(100, 100, 150, 150)
      union = r1.union(r2)
      union.min.x.should eq(0)
      union.min.y.should eq(0)
      union.max.x.should eq(150)
      union.max.y.should eq(150)
    end

    it "returns other rectangle when one is empty" do
      r1 = Image::Rectangle.new(Image::Point.new(0, 0), Image::Point.new(0, 0))
      r2 = Image.rect(10, 10, 50, 50)
      union = r1.union(r2)
      union.should eq(r2)
    end
  end

  describe "#overlaps?" do
    it "returns true for overlapping rectangles" do
      r1 = Image.rect(0, 0, 100, 100)
      r2 = Image.rect(50, 50, 150, 150)
      r1.overlaps?(r2).should be_true
    end

    it "returns false for non-overlapping rectangles" do
      r1 = Image.rect(0, 0, 50, 50)
      r2 = Image.rect(100, 100, 150, 150)
      r1.overlaps?(r2).should be_false
    end
  end

  describe "#in?" do
    it "returns true when rectangle is contained in other" do
      r1 = Image.rect(10, 10, 50, 50)
      r2 = Image.rect(0, 0, 100, 100)
      r1.in?(r2).should be_true
    end

    it "returns false when rectangle is not contained" do
      r1 = Image.rect(0, 0, 100, 100)
      r2 = Image.rect(10, 10, 50, 50)
      r1.in?(r2).should be_false
    end
  end

  describe "#canon" do
    it "ensures min < max by swapping if needed" do
      rect = Image::Rectangle.new(Image::Point.new(100, 100), Image::Point.new(0, 0))
      canon = rect.canon
      canon.min.x.should eq(0)
      canon.min.y.should eq(0)
      canon.max.x.should eq(100)
      canon.max.y.should eq(100)
    end
  end
end

describe Image do
  describe ".rect" do
    it "creates a rectangle with automatic min/max ordering" do
      rect = Image.rect(100, 100, 0, 0)
      rect.min.x.should eq(0)
      rect.min.y.should eq(0)
      rect.max.x.should eq(100)
      rect.max.y.should eq(100)
    end
  end

  describe ".point" do
    it "creates a point from x and y coordinates" do
      point = Image.point(10, 20)
      point.x.should eq(10)
      point.y.should eq(20)
    end
  end
end
