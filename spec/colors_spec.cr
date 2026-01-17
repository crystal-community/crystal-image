require "./spec_helper"

describe Image::Color::RGBA8 do
  it "creates a color with r, g, b, a values" do
    color = Image::Color::RGBA8.new(255, 128, 64, 200)
    color.r.should eq(255)
    color.g.should eq(128)
    color.b.should eq(64)
    color.a.should eq(200)
  end

  it "defaults alpha to 255 when not provided" do
    color = Image::Color::RGBA8.new(255, 0, 0)
    color.a.should eq(255)
  end
end

describe Image::Color::NRGBA8 do
  it "creates a non-premultiplied color" do
    color = Image::Color::NRGBA8.new(255, 128, 64, 128)
    color.r.should eq(255)
    color.g.should eq(128)
    color.b.should eq(64)
    color.a.should eq(128)
  end

  it "defaults alpha to 255 when not provided" do
    color = Image::Color::NRGBA8.new(255, 0, 0)
    color.a.should eq(255)
  end
end

describe Image::Color::RGB8 do
  it "creates an RGB color without alpha" do
    color = Image::Color::RGB8.new(255, 128, 64)
    color.r.should eq(255)
    color.g.should eq(128)
    color.b.should eq(64)
  end
end

describe Image::Color::Gray8 do
  it "creates a grayscale value" do
    color = Image::Color::Gray8.new(128)
    color.y.should eq(128)
  end
end

describe Image::Color::Alpha8 do
  it "creates an alpha-only value" do
    color = Image::Color::Alpha8.new(200)
    color.a.should eq(200)
  end
end

describe Image::Color::RGBA16 do
  it "creates a 16-bit color" do
    color = Image::Color::RGBA16.new(65535, 32768, 16384, 65535)
    color.r.should eq(65535)
    color.g.should eq(32768)
    color.b.should eq(16384)
    color.a.should eq(65535)
  end

  it "defaults alpha to 65535 when not provided" do
    color = Image::Color::RGBA16.new(65535, 0, 0)
    color.a.should eq(65535)
  end
end

describe Image::Color::NRGBA16 do
  it "creates a 16-bit non-premultiplied color" do
    color = Image::Color::NRGBA16.new(65535, 32768, 16384, 32768)
    color.r.should eq(65535)
    color.g.should eq(32768)
    color.b.should eq(16384)
    color.a.should eq(32768)
  end

  it "defaults alpha to 65535 when not provided" do
    color = Image::Color::NRGBA16.new(65535, 0, 0)
    color.a.should eq(65535)
  end
end

describe Image::Color::RGB16 do
  it "creates a 16-bit RGB color" do
    color = Image::Color::RGB16.new(65535, 32768, 16384)
    color.r.should eq(65535)
    color.g.should eq(32768)
    color.b.should eq(16384)
  end
end

describe Image::Color::Gray16 do
  it "creates a 16-bit grayscale value" do
    color = Image::Color::Gray16.new(32768)
    color.y.should eq(32768)
  end
end

describe Image::Color::Alpha16 do
  it "creates a 16-bit alpha value" do
    color = Image::Color::Alpha16.new(32768)
    color.a.should eq(32768)
  end
end

describe Image::Color::YCbCr8 do
  it "creates a YCbCr color" do
    color = Image::Color::YCbCr8.new(128, 128, 128)
    color.y.should eq(128)
    color.cb.should eq(128)
    color.cr.should eq(128)
  end
end

describe Image::Color::NYCbCrA8 do
  it "creates a YCbCr color with alpha" do
    color = Image::Color::NYCbCrA8.new(128, 128, 128, 255)
    color.y.should eq(128)
    color.cb.should eq(128)
    color.cr.should eq(128)
    color.a.should eq(255)
  end
end

describe Image::Color::CMYK8 do
  it "creates a CMYK color" do
    color = Image::Color::CMYK8.new(100, 50, 25, 10)
    color.c.should eq(100)
    color.m.should eq(50)
    color.y.should eq(25)
    color.k.should eq(10)
  end
end

describe Image::Color::HSL do
  it "creates an HSL color" do
    color = Image::Color::HSL.new(120.0, 1.0, 0.5)
    color.h.should eq(120.0)
    color.s.should eq(1.0)
    color.l.should eq(0.5)
  end
end

describe Image::Color::HSV do
  it "creates an HSV color" do
    color = Image::Color::HSV.new(240.0, 0.8, 0.9)
    color.h.should eq(240.0)
    color.s.should eq(0.8)
    color.v.should eq(0.9)
  end
end

describe Image::Color::LAB do
  it "creates a LAB color" do
    color = Image::Color::LAB.new(50.0, 25.0, -30.0)
    color.l.should eq(50.0)
    color.a.should eq(25.0)
    color.b.should eq(-30.0)
  end
end
