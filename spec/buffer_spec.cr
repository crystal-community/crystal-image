require "./spec_helper"

describe Image::PixelBuffer do
  describe "interface methods" do
    it "provides array-style access via []" do
      img = Image.rgba(10, 10)
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img[5, 5] = color
      img[5, 5].should eq(color)
    end

    it "provides width and height methods" do
      img = Image.rgba(100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
    end

    it "provides bounds method" do
      img = Image.rgba(100, 50)
      bounds = img.bounds
      bounds.width.should eq(100)
      bounds.height.should eq(50)
    end
  end

  describe "Range Operator" do
    describe "#[] with ranges" do
      it "creates sub-image with closed ranges" do
        img = Image::RGBA8.new(Image.rect(0, 0, 100, 100))

        # Fill with some data
        c1 = Image::Color::RGBA8.new(10, 0, 0, 255)
        img[50, 50] = c1

        # Slice: x: 40..60, y: 40..60
        sub = img[40..60, 40..60]

        sub.width.should eq(21) # inclusive (60-40+1)
        sub.height.should eq(21)
        sub.bounds.min.x.should eq(40)
        sub[50, 50].should eq(c1)
      end

      it "creates sub-image with exclusive ranges" do
        img = Image::RGBA8.new(Image.rect(0, 0, 100, 100))
        sub = img[10...20, 10...20]
        sub.width.should eq(10) # exclusive (20-10)
      end

      it "handles open ranges (beginless)" do
        img = Image::RGBA8.new(Image.rect(0, 0, 100, 100))
        sub = img[..19, ..19]
        sub.width.should eq(20) # 0 to 19 inclusive
        sub.bounds.min.x.should eq(0)
      end

      it "handles open ranges (endless)" do
        img = Image::RGBA8.new(Image.rect(0, 0, 100, 100))
        sub = img[90.., 90..]
        sub.width.should eq(10) # 90 to 99
        sub.bounds.min.x.should eq(90)
      end
    end
  end

  describe "PixelBuffer Ops" do
    describe "#each_pixel" do
      it "iterates over all pixels with coordinates" do
        img = Image::RGBA8.new(Image.rect(0, 0, 2, 2))
        count = 0
        coords = [] of Tuple(Int32, Int32)

        img.each_pixel do |_, x, y|
          count += 1
          coords << {x, y}
        end

        count.should eq(4)
        coords.should contain({0, 0})
        coords.should contain({1, 0})
        coords.should contain({0, 1})
        coords.should contain({1, 1})
      end
    end

    describe "#map!" do
      it "modifies pixels in place" do
        img = Image::Gray8.new(Image.rect(0, 0, 10, 10))
        img.fill(Image::Color::Gray8.new(10))

        img.map! do |pixel|
          Image::Color::Gray8.new(pixel.y + 10)
        end

        img.at(0, 0).y.should eq(20)
        img.at(9, 9).y.should eq(20)
      end
    end

    describe "#fill" do
      it "sets all pixels to color" do
        img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
        color = Image::Color::RGBA8.new(255, 0, 255, 255)

        img.fill(color)

        img.at(0, 0).should eq(color)
        img.at(5, 5).should eq(color)
        img.at(9, 9).should eq(color)
      end
    end
  end
end
