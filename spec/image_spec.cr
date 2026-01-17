require "./spec_helper"

describe Image::RGBA8 do
  describe "#initialize" do
    it "creates an image with given bounds" do
      img = Image::RGBA8.new(Image.rect(0, 0, 100, 50))
      img.width.should eq(100)
      img.height.should eq(50)
    end

    it "initializes with transparent black pixels" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      pixel = img[5, 5]
      pixel.r.should eq(0)
      pixel.g.should eq(0)
      pixel.b.should eq(0)
      pixel.a.should eq(0)
    end

    it "raises error for dimensions that are too large" do
      expect_raises(ArgumentError, "Image dimensions too large") do
        Image::RGBA8.new(Image.rect(0, 0, 100000, 100000))
      end
    end
  end

  describe "#at and #set" do
    it "gets and sets pixels" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::RGBA8.new(255, 128, 64, 200)
      img.set(5, 5, color)
      img.at(5, 5).should eq(color)
    end

    it "unsafe_at gets pixels without bounds check" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::RGBA8.new(1, 2, 3, 4)
      img.set(1, 1, color)
      img.unsafe_at(1, 1).should eq(color)
    end

    it "unsafe_at gets pixels without bounds check" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::RGBA8.new(1, 2, 3, 4)
      img.set(1, 1, color)
      img.unsafe_at(1, 1).should eq(color)
    end

    it "returns transparent black for out-of-bounds coordinates" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      pixel = img.at(100, 100)
      pixel.r.should eq(0)
      pixel.g.should eq(0)
      pixel.b.should eq(0)
      pixel.a.should eq(0)
    end

    it "ignores set for out-of-bounds coordinates" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img.set(100, 100, color) # Should not crash
    end
  end

  describe "#pix" do
    it "provides direct access to byte buffer with correct size" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      img.pix.size.should eq(10 * 10 * 4)
    end
  end

  describe "#stride" do
    it "returns bytes per row" do
      img = Image::RGBA8.new(Image.rect(0, 0, 10, 10))
      img.stride.should eq(10 * 4)
    end
  end

  describe "#sub_image" do
    it "creates a sub-image sharing the same buffer" do
      img = Image::RGBA8.new(Image.rect(0, 0, 100, 100))
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img[50, 50] = color

      sub = img.sub_image(Image.rect(40, 40, 60, 60))
      sub.width.should eq(20)
      sub.height.should eq(20)
      sub[50, 50].should eq(color)
    end

    it "modifying sub-image affects original" do
      img = Image::RGBA8.new(Image.rect(0, 0, 100, 100))
      sub = img.sub_image(Image.rect(10, 10, 20, 20))

      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      sub[10, 10] = color
      img[10, 10].should eq(color)
    end

    it "returns empty image for non-overlapping rectangle" do
      img = Image::RGBA8.new(Image.rect(0, 0, 100, 100))
      sub = img.sub_image(Image.rect(200, 200, 300, 300))
      sub.bounds.empty?.should be_true
    end
  end
end

describe Image::NRGBA8 do
  describe "#initialize" do
    it "creates an image with given bounds" do
      img = Image::NRGBA8.new(Image.rect(0, 0, 100, 50))
      img.width.should eq(100)
      img.height.should eq(50)
    end

    it "initializes with transparent black pixels" do
      img = Image::NRGBA8.new(Image.rect(0, 0, 10, 10))
      pixel = img[5, 5]
      pixel.r.should eq(0)
      pixel.g.should eq(0)
      pixel.b.should eq(0)
      pixel.a.should eq(0)
    end
  end

  describe "#at and #set" do
    it "gets and sets pixels" do
      img = Image::NRGBA8.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::NRGBA8.new(255, 128, 64, 200)
      img.set(5, 5, color)
      img.at(5, 5).should eq(color)
    end
  end

  describe "#sub_image" do
    it "creates a sub-image" do
      img = Image::NRGBA8.new(Image.rect(0, 0, 100, 100))
      sub = img.sub_image(Image.rect(10, 10, 50, 50))
      sub.width.should eq(40)
      sub.height.should eq(40)
    end
  end
end

describe Image::Gray8 do
  describe "#initialize" do
    it "creates a grayscale image" do
      img = Image::Gray8.new(Image.rect(0, 0, 100, 50))
      img.width.should eq(100)
      img.height.should eq(50)
    end

    it "initializes with black pixels" do
      img = Image::Gray8.new(Image.rect(0, 0, 10, 10))
      pixel = img[5, 5]
      pixel.y.should eq(0)
    end
  end

  describe "#at and #set" do
    it "gets and sets grayscale pixels" do
      img = Image::Gray8.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::Gray8.new(128)
      img.set(5, 5, color)
      img.at(5, 5).should eq(color)
    end

    it "unsafe_at gets pixels without bounds check" do
      img = Image::Gray8.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::Gray8.new(128)
      img.set(2, 2, color)
      img.unsafe_at(2, 2).should eq(color)
    end
  end

  describe "#pix" do
    it "uses 1 byte per pixel" do
      img = Image::Gray8.new(Image.rect(0, 0, 10, 10))
      img.pix.size.should eq(10 * 10)
    end
  end

  describe "#sub_image" do
    it "creates a sub-image" do
      img = Image::Gray8.new(Image.rect(0, 0, 100, 100))
      sub = img.sub_image(Image.rect(10, 10, 50, 50))
      sub.width.should eq(40)
      sub.height.should eq(40)
    end
  end
end

describe Image::RGBA16 do
  describe "#initialize" do
    it "creates a 16-bit image" do
      img = Image::RGBA16.new(Image.rect(0, 0, 100, 50))
      img.width.should eq(100)
      img.height.should eq(50)
    end

    it "initializes with transparent black pixels" do
      img = Image::RGBA16.new(Image.rect(0, 0, 10, 10))
      pixel = img[5, 5]
      pixel.r.should eq(0)
      pixel.g.should eq(0)
      pixel.b.should eq(0)
      pixel.a.should eq(0)
    end
  end

  describe "#at and #set" do
    it "gets and sets 16-bit pixels" do
      img = Image::RGBA16.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::RGBA16.new(65535, 32768, 16384, 65535)
      img.set(5, 5, color)
      img.at(5, 5).should eq(color)
    end

    it "unsafe_at gets pixels without bounds check" do
      img = Image::RGBA16.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::RGBA16.new(65535, 32768, 16384, 65535)
      img.set(3, 3, color)
      img.unsafe_at(3, 3).should eq(color)
    end
  end

  describe "#pix" do
    it "uses 8 bytes per pixel" do
      img = Image::RGBA16.new(Image.rect(0, 0, 10, 10))
      img.pix.size.should eq(10 * 10 * 8)
    end
  end

  describe "#sub_image" do
    it "creates a sub-image" do
      img = Image::RGBA16.new(Image.rect(0, 0, 100, 100))
      sub = img.sub_image(Image.rect(10, 10, 50, 50))
      sub.width.should eq(40)
      sub.height.should eq(40)
    end
  end
end

describe Image::NRGBA16 do
  describe "#initialize" do
    it "creates a 16-bit non-premultiplied image" do
      img = Image::NRGBA16.new(Image.rect(0, 0, 100, 50))
      img.width.should eq(100)
      img.height.should eq(50)
    end
  end

  describe "#at and #set" do
    it "gets and sets 16-bit pixels" do
      img = Image::NRGBA16.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::NRGBA16.new(65535, 32768, 16384, 32768)
      img.set(5, 5, color)
      img.at(5, 5).should eq(color)
    end
  end

  describe "#sub_image" do
    it "creates a sub-image" do
      img = Image::NRGBA16.new(Image.rect(0, 0, 100, 100))
      sub = img.sub_image(Image.rect(10, 10, 50, 50))
      sub.width.should eq(40)
      sub.height.should eq(40)
    end
  end
end

describe Image::Gray16 do
  describe "#initialize" do
    it "creates a 16-bit grayscale image" do
      img = Image::Gray16.new(Image.rect(0, 0, 100, 50))
      img.width.should eq(100)
      img.height.should eq(50)
    end

    it "initializes with black pixels" do
      img = Image::Gray16.new(Image.rect(0, 0, 10, 10))
      pixel = img[5, 5]
      pixel.y.should eq(0)
    end
  end

  describe "#at and #set" do
    it "gets and sets 16-bit grayscale pixels" do
      img = Image::Gray16.new(Image.rect(0, 0, 10, 10))
      color = Image::Color::Gray16.new(32768)
      img.set(5, 5, color)
      img.at(5, 5).should eq(color)
    end
  end

  describe "#pix" do
    it "uses 2 bytes per pixel" do
      img = Image::Gray16.new(Image.rect(0, 0, 10, 10))
      img.pix.size.should eq(10 * 10 * 2)
    end
  end

  describe "#sub_image" do
    it "creates a sub-image" do
      img = Image::Gray16.new(Image.rect(0, 0, 100, 100))
      sub = img.sub_image(Image.rect(10, 10, 50, 50))
      sub.width.should eq(40)
      sub.height.should eq(40)
    end
  end
end

describe Image::Uniform do
  describe "#initialize" do
    it "creates a uniform color image with rectangle" do
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img = Image::Uniform.new(color, Image.rect(0, 0, 100, 100))
      img.width.should eq(100)
      img.height.should eq(100)
    end

    it "creates a uniform color image with width and height" do
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img = Image::Uniform.new(color, 100, 100)
      img.width.should eq(100)
      img.height.should eq(100)
    end
  end

  describe "#at" do
    it "returns the same color for all coordinates" do
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img = Image::Uniform.new(color, 100, 100)
      img.at(0, 0).should eq(color)
      img.at(50, 50).should eq(color)
      img.at(50, 50).should eq(color)
      img.at(99, 99).should eq(color)
    end

    it "unsafe_at returns the same color" do
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img = Image::Uniform.new(color, 10, 10)
      img.unsafe_at(5, 5).should eq(color)
    end

    it "unsafe_at returns the same color" do
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img = Image::Uniform.new(color, 10, 10)
      img.unsafe_at(5, 5).should eq(color)
    end
  end

  describe "#set" do
    it "is a no-op for uniform images" do
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img = Image::Uniform.new(color, 100, 100)
      different_color = Image::Color::RGBA8.new(0, 255, 0, 255)
      img.set(50, 50, different_color)
      img.at(50, 50).should eq(color) # Still returns original color
    end
  end
end
