require "./spec_helper"

describe "Image opaque? method" do
  describe "RGBA8" do
    it "returns true for fully opaque image" do
      img = Image.rgba(10, 10)
      # Fill with opaque red
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.rgba(255, 0, 0, 255)
        end
      end
      img.opaque?.should be_true
    end

    it "returns false for image with any transparency" do
      img = Image.rgba(10, 10)
      # Fill with opaque pixels
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.rgba(255, 0, 0, 255)
        end
      end
      # Add one transparent pixel
      img[5, 5] = Image::Color.rgba(255, 0, 0, 128)
      img.opaque?.should be_false
    end

    it "returns false for default initialized image (transparent)" do
      img = Image.rgba(10, 10)
      img.opaque?.should be_false
    end
  end

  describe "NRGBA8" do
    it "returns true for fully opaque image" do
      img = Image.nrgba(10, 10)
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.nrgba(255, 0, 0, 255)
        end
      end
      img.opaque?.should be_true
    end

    it "returns false for image with any transparency" do
      img = Image.nrgba(10, 10)
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.nrgba(255, 0, 0, 255)
        end
      end
      img[5, 5] = Image::Color.nrgba(255, 0, 0, 128)
      img.opaque?.should be_false
    end
  end

  describe "Gray8" do
    it "always returns true (no alpha channel)" do
      img = Image.gray(10, 10)
      img.opaque?.should be_true
    end
  end

  describe "RGBA16" do
    it "returns true for fully opaque image" do
      img = Image.rgba16(10, 10)
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.rgba16(65535, 0, 0, 65535)
        end
      end
      img.opaque?.should be_true
    end

    it "returns false for image with any transparency" do
      img = Image.rgba16(10, 10)
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.rgba16(65535, 0, 0, 65535)
        end
      end
      img[5, 5] = Image::Color.rgba16(65535, 0, 0, 32768)
      img.opaque?.should be_false
    end
  end

  describe "NRGBA16" do
    it "returns true for fully opaque image" do
      img = Image.nrgba16(10, 10)
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.nrgba16(65535, 0, 0, 65535)
        end
      end
      img.opaque?.should be_true
    end

    it "returns false for image with any transparency" do
      img = Image.nrgba16(10, 10)
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = Image::Color.nrgba16(65535, 0, 0, 65535)
        end
      end
      img[5, 5] = Image::Color.nrgba16(65535, 0, 0, 32768)
      img.opaque?.should be_false
    end
  end

  describe "Gray16" do
    it "always returns true (no alpha channel)" do
      img = Image.gray16(10, 10)
      img.opaque?.should be_true
    end
  end

  describe "Uniform" do
    it "returns true for opaque RGBA8 color" do
      color = Image::Color.rgba(255, 0, 0, 255)
      img = Image.uniform(color, 100, 100)
      img.opaque?.should be_true
    end

    it "returns false for transparent RGBA8 color" do
      color = Image::Color.rgba(255, 0, 0, 128)
      img = Image.uniform(color, 100, 100)
      img.opaque?.should be_false
    end

    it "returns true for opaque NRGBA8 color" do
      color = Image::Color.nrgba(255, 0, 0, 255)
      img = Image.uniform(color, 100, 100)
      img.opaque?.should be_true
    end

    it "returns false for transparent NRGBA8 color" do
      color = Image::Color.nrgba(255, 0, 0, 128)
      img = Image.uniform(color, 100, 100)
      img.opaque?.should be_false
    end

    it "returns true for Gray8 color (no alpha)" do
      color = Image::Color.gray(128)
      img = Image.uniform(color, 100, 100)
      img.opaque?.should be_true
    end

    it "returns true for opaque RGBA16 color" do
      color = Image::Color.rgba16(65535, 0, 0, 65535)
      img = Image.uniform(color, 100, 100)
      img.opaque?.should be_true
    end

    it "returns false for transparent RGBA16 color" do
      color = Image::Color.rgba16(65535, 0, 0, 32768)
      img = Image.uniform(color, 100, 100)
      img.opaque?.should be_false
    end
  end
end
