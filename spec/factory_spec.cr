require "./spec_helper"

describe "Image factory methods" do
  describe ".rgba" do
    it "creates image with correct dimensions and bounds" do
      img = Image.rgba(100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
      img.bounds.min.x.should eq(0)
      img.bounds.min.y.should eq(0)
      img.bounds.max.x.should eq(100)
      img.bounds.max.y.should eq(50)
    end
  end

  describe ".nrgba" do
    it "creates image with correct dimensions" do
      img = Image.nrgba(100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
    end
  end

  describe ".gray" do
    it "creates image with correct dimensions" do
      img = Image.gray(100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
    end
  end

  describe ".rgba16" do
    it "creates image with correct dimensions" do
      img = Image.rgba16(100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
    end
  end

  describe ".nrgba16" do
    it "creates image with correct dimensions" do
      img = Image.nrgba16(100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
    end
  end

  describe ".gray16" do
    it "creates image with correct dimensions" do
      img = Image.gray16(100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
    end
  end

  describe ".uniform" do
    it "returns same color for all pixels" do
      color = Image::Color::RGBA8.new(255, 0, 0, 255)
      img = Image.uniform(color, 100, 50)
      img.width.should eq(100)
      img.height.should eq(50)
      img[0, 0].should eq(color)
      img[25, 25].should eq(color)
      img[99, 49].should eq(color)
    end

    it "works with different color types" do
      gray = Image::Color::Gray8.new(128)
      img = Image.uniform(gray, 100, 50)
      img[25, 25].should eq(gray)
    end
  end
end
