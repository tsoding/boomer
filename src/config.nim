import strutils
import x11/x

type Crop* = object
  x*: cint
  y*: cint
  w*: cuint
  h*: cuint

type Config* = object
  min_scale*: float
  scroll_speed*: float
  drag_friction*: float
  scale_friction*: float
  crop*: Crop

const defaultConfig* = Config(
  min_scale: 0.01,
  scroll_speed: 1.5,
  drag_friction: 6.0,
  scale_friction: 4.0,
  crop: Crop(x: 0, y: 0, w: 0, h: 0),
)

proc parseCrop*(value: string): Crop =
  let parts = value.strip.split({'x', '+'})
  if parts.len != 4:
    quit "Invalid crop `$#` (expected WxH+X+Y, e.g. 3840x2160+0+0)" % [value]
  result = Crop(
    w: parseInt(parts[0]).cuint,
    h: parseInt(parts[1]).cuint,
    x: parseInt(parts[2]).cint,
    y: parseInt(parts[3]).cint,
  )

proc loadConfig*(filePath: string): Config =
  result = defaultConfig
  for rawLine in filePath.lines:
    let line = rawLine.strip
    if line.len == 0 or line[0] == '#':
      continue
    let pair = line.split('=', 1)
    let key = pair[0].strip
    let value = pair[1].strip
    case key
    of "min_scale":
      result.min_scale = parseFloat(value)
    of "scroll_speed":
      result.scroll_speed = parseFloat(value)
    of "drag_friction":
      result.drag_friction = parseFloat(value)
    of "scale_friction":
      result.scale_friction = parseFloat(value)
    of "crop":
      result.crop = parseCrop(value)
    else:
      quit "Unknown config key `$#`" % [key]

proc generateDefaultConfig*(filePath: string) =
  var f = open(filePath, fmWrite)
  defer: f.close
  f.write("min_scale = ", defaultConfig.min_scale, "\n")
  f.write("scroll_speed = ", defaultConfig.scroll_speed, "\n")
  f.write("drag_friction = ", defaultConfig.drag_friction, "\n")
  f.write("scale_friction = ", defaultConfig.scale_friction, "\n")
  f.write("crop = ", defaultConfig.crop.w, "x", defaultConfig.crop.h, "+", defaultConfig.crop.x, "+", defaultConfig.crop.y, "\n")
