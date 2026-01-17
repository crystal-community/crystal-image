require "./spec_helper"

describe "Image::Color factory methods" do
  describe ".rgba" do
    it "creates color with correct values" do
      color = Image::Color.rgba(255, 128, 64, 200)
      color.r.should eq(255)
      color.g.should eq(128)
      color.b.should eq(64)
      color.a.should eq(200)
    end

    it "defaults alpha to 255" do
      color = Image::Color.rgba(255, 0, 0)
      color.a.should eq(255)
    end
  end

  describe ".nrgba" do
    it "creates color with correct values" do
      color = Image::Color.nrgba(255, 128, 64, 128)
      color.r.should eq(255)
      color.g.should eq(128)
      color.b.should eq(64)
      color.a.should eq(128)
    end

    it "defaults alpha to 255" do
      color = Image::Color.nrgba(255, 0, 0)
      color.a.should eq(255)
    end
  end

  describe ".rgb" do
    it "creates color with correct values" do
      color = Image::Color.rgb(255, 128, 64)
      color.r.should eq(255)
      color.g.should eq(128)
      color.b.should eq(64)
    end
  end

  describe ".gray" do
    it "creates color with correct value" do
      color = Image::Color.gray(128)
      color.y.should eq(128)
    end
  end

  describe ".alpha" do
    it "creates alpha value" do
      color = Image::Color.alpha(200)
      color.a.should eq(200)
    end
  end

  describe ".rgba16" do
    it "creates color with correct values" do
      color = Image::Color.rgba16(65535, 32768, 16384, 65535)
      color.r.should eq(65535)
      color.g.should eq(32768)
      color.b.should eq(16384)
      color.a.should eq(65535)
    end

    it "defaults alpha to 65535" do
      color = Image::Color.rgba16(65535, 0, 0)
      color.a.should eq(65535)
    end
  end

  describe ".nrgba16" do
    it "creates color with correct values" do
      color = Image::Color.nrgba16(65535, 32768, 16384, 32768)
      color.r.should eq(65535)
      color.g.should eq(32768)
      color.b.should eq(16384)
      color.a.should eq(32768)
    end

    it "defaults alpha to 65535" do
      color = Image::Color.nrgba16(65535, 0, 0)
      color.a.should eq(65535)
    end
  end

  describe ".rgb16" do
    it "creates color with correct values" do
      color = Image::Color.rgb16(65535, 32768, 16384)
      color.r.should eq(65535)
      color.g.should eq(32768)
      color.b.should eq(16384)
    end
  end

  describe ".gray16" do
    it "creates color with correct value" do
      color = Image::Color.gray16(32768)
      color.y.should eq(32768)
    end
  end

  describe ".alpha16" do
    it "creates alpha value" do
      color = Image::Color.alpha16(32768)
      color.a.should eq(32768)
    end
  end

  describe ".ycbcr" do
    it "creates color with correct values" do
      color = Image::Color.ycbcr(128, 128, 128)
      color.y.should eq(128)
      color.cb.should eq(128)
      color.cr.should eq(128)
    end
  end

  describe ".nycbcra" do
    it "creates color with correct values" do
      color = Image::Color.nycbcra(128, 128, 128, 255)
      color.y.should eq(128)
      color.cb.should eq(128)
      color.cr.should eq(128)
      color.a.should eq(255)
    end
  end

  describe ".cmyk" do
    it "creates color with correct values" do
      color = Image::Color.cmyk(100, 50, 25, 10)
      color.c.should eq(100)
      color.m.should eq(50)
      color.y.should eq(25)
      color.k.should eq(10)
    end
  end

  describe ".hsl" do
    it "creates color with correct values" do
      color = Image::Color.hsl(120.0, 1.0, 0.5)
      color.h.should eq(120.0)
      color.s.should eq(1.0)
      color.l.should eq(0.5)
    end
  end

  describe ".hsv" do
    it "creates color with correct values" do
      color = Image::Color.hsv(240.0, 0.8, 0.9)
      color.h.should eq(240.0)
      color.s.should eq(0.8)
      color.v.should eq(0.9)
    end
  end

  describe ".lab" do
    it "creates color with correct values" do
      color = Image::Color.lab(50.0, 25.0, -30.0)
      color.l.should eq(50.0)
      color.a.should eq(25.0)
      color.b.should eq(-30.0)
    end
  end
end

describe "Using color factory methods in practice" do
  it "makes color creation more concise" do
    old_red = Image::Color::RGBA8.new(255, 0, 0, 255)
    new_red = Image::Color.rgba(255, 0, 0, 255)

    old_red.should eq(new_red)
  end

  it "works seamlessly with image operations" do
    img = Image.rgba(10, 10)
    red = Image::Color.rgba(255, 0, 0, 255)
    img[5, 5] = red

    img[5, 5].should eq(red)
  end
end
