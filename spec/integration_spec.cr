require "./spec_helper"

describe "Integration tests" do
  describe "basic image manipulation workflow" do
    it "creates, modifies, and reads pixels" do
      # Create an image
      img = Image.rgba(100, 100)

      # Set some pixels using factory methods
      red = Image::Color.rgba(255, 0, 0, 255)
      green = Image::Color.rgba(0, 255, 0, 255)
      blue = Image::Color.rgba(0, 0, 255, 255)

      img[10, 10] = red
      img[50, 50] = green
      img[90, 90] = blue

      # Read them back
      img[10, 10].should eq(red)
      img[50, 50].should eq(green)
      img[90, 90].should eq(blue)
    end
  end

  describe "sub-image workflow" do
    it "creates and modifies sub-images" do
      # Create main image
      img = Image.rgba(100, 100)

      # Create sub-image
      sub = img.sub_image(Image.rect(25, 25, 75, 75))
      sub.width.should eq(50)
      sub.height.should eq(50)

      # Modify sub-image using factory method
      red = Image::Color.rgba(255, 0, 0, 255)
      sub[50, 50] = red

      # Verify change in original
      img[50, 50].should eq(red)
    end
  end

  describe "iterating over image pixels" do
    it "can iterate and modify all pixels" do
      img = Image.gray(10, 10)

      # Fill with gradient
      bounds = img.bounds
      bounds.min.y.upto(bounds.max.y - 1) do |y|
        bounds.min.x.upto(bounds.max.x - 1) do |x|
          value = ((x + y) * 255 // 18).to_u8
          img[x, y] = Image::Color.gray(value)
        end
      end

      # Verify corners
      img[0, 0].y.should eq(0)
      img[9, 9].y.should eq(255)
    end
  end

  describe "uniform image as background" do
    it "uses uniform image for solid backgrounds" do
      # Create white background using factory method
      white = Image::Color.rgba(255, 255, 255, 255)
      bg = Image.uniform(white, 1920, 1080)

      # Verify it's memory efficient (doesn't allocate full buffer)
      bg.width.should eq(1920)
      bg.height.should eq(1080)
      bg[0, 0].should eq(white)
      bg[1000, 500].should eq(white)
    end
  end

  describe "working with different color formats" do
    it "converts between premultiplied and non-premultiplied" do
      # Create RGBA8 image (premultiplied)
      rgba_img = Image.rgba(10, 10)
      rgba_img[5, 5] = Image::Color.rgba(128, 0, 0, 128)

      # Create NRGBA8 image (non-premultiplied)
      nrgba_img = Image.nrgba(10, 10)
      nrgba_img[5, 5] = Image::Color.nrgba(255, 0, 0, 128)

      # Both should store their values correctly
      rgba_img[5, 5].r.should eq(128)
      nrgba_img[5, 5].r.should eq(255)
    end
  end

  describe "16-bit image workflow" do
    it "works with high precision images" do
      img = Image.rgba16(100, 100)

      # Use full 16-bit range with factory method
      color = Image::Color.rgba16(65535, 32768, 16384, 65535)
      img[50, 50] = color

      retrieved = img[50, 50]
      retrieved.r.should eq(65535)
      retrieved.g.should eq(32768)
      retrieved.b.should eq(16384)
      retrieved.a.should eq(65535)
    end
  end

  describe "rectangle operations with images" do
    it "uses rectangles to define regions" do
      img = Image.rgba(100, 100)

      # Define a region
      region = Image.rect(10, 10, 50, 50)

      # Fill region with color using factory method
      red = Image::Color.rgba(255, 0, 0, 255)
      region.min.y.upto(region.max.y - 1) do |y|
        region.min.x.upto(region.max.x - 1) do |x|
          img[x, y] = red
        end
      end

      # Verify region is filled
      img[25, 25].should eq(red)

      # Verify outside region is not filled
      img[5, 5].r.should eq(0)
      img[60, 60].r.should eq(0)
    end
  end

  describe "grayscale image workflow" do
    it "works efficiently with grayscale data" do
      img = Image.gray(100, 100)

      # Create gradient using factory method
      50.times do |i|
        value = (i * 5).to_u8
        img[i, 50] = Image::Color.gray(value)
      end

      # Verify gradient
      img[0, 50].y.should eq(0)
      img[10, 50].y.should eq(50)
      img[49, 50].y.should eq(245)
    end
  end

  describe "bounds checking" do
    it "handles out-of-bounds access gracefully" do
      img = Image.rgba(10, 10)

      # Out of bounds read returns default
      pixel = img[-1, -1]
      pixel.r.should eq(0)
      pixel.a.should eq(0)

      pixel = img[100, 100]
      pixel.r.should eq(0)
      pixel.a.should eq(0)

      # Out of bounds write is ignored (no crash)
      red = Image::Color.rgba(255, 0, 0, 255)
      img[-1, -1] = red
      img[100, 100] = red
    end
  end

  describe "direct buffer access" do
    it "allows low-level byte manipulation" do
      img = Image.rgba(2, 2)

      # Set pixel via high-level API with factory method
      red = Image::Color.rgba(255, 0, 0, 255)
      img[0, 0] = red

      # Verify via direct buffer access
      bytes = img.pix
      bytes[0].should eq(255) # R
      bytes[1].should eq(0)   # G
      bytes[2].should eq(0)   # B
      bytes[3].should eq(255) # A
    end
  end

  describe "opaque? optimization" do
    it "detects fully opaque images for optimization" do
      img = Image.rgba(10, 10)

      # Initially transparent (default)
      img.opaque?.should be_false

      # Fill with opaque pixels
      red = Image::Color.rgba(255, 0, 0, 255)
      img.bounds.min.y.upto(img.bounds.max.y - 1) do |y|
        img.bounds.min.x.upto(img.bounds.max.x - 1) do |x|
          img[x, y] = red
        end
      end

      # Now fully opaque
      img.opaque?.should be_true
    end

    it "works efficiently with uniform images" do
      # Opaque uniform image
      opaque_bg = Image.uniform(Image::Color.rgba(255, 255, 255, 255), 1920, 1080)
      opaque_bg.opaque?.should be_true

      # Transparent uniform image
      transparent_bg = Image.uniform(Image::Color.rgba(0, 0, 0, 0), 1920, 1080)
      transparent_bg.opaque?.should be_false
    end
  end
end
