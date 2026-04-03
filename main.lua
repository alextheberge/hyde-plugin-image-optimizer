-- LEGACY PLUGIN - Pre-migration version
-- This is a legacy implementation retained for backward compatibility.
-- For new development, use the canonical implementation in plugins/image-optimizer/main.lua
-- which uses the modern hyde.* API and scoped permissions.
--
-- Image Optimizer Plugin for Hyde
-- Compress and optimize images for better performance

hyde.log("info", "Image Optimizer plugin loaded")

local function result_ok(command, data, warnings)
  data = data or {}
  if command then data.command = command end
  local payload = { data = data }
  if warnings and #warnings > 0 then payload.warnings = warnings end
  return true, payload
end

local function result_err(command, message)
  local payload = { errors = { message } }
  if command then
    payload.data = { command = command }
  end
  return false, payload
end

-- Supported image formats
local supported_formats = {
  jpg = true,
  jpeg = true,
  png = true,
  gif = true,
  webp = true
}

-- Get image file size
local function get_file_size(path)
  local stat = hyde.fs.stat(path)
  return stat and stat.size or 0
end

-- Format bytes for display
local function format_bytes(bytes)
  if bytes < 1024 then
    return string.format("%d B", bytes)
  elseif bytes < 1024 * 1024 then
    return string.format("%.1f KB", bytes / 1024)
  else
    return string.format("%.2f MB", bytes / (1024 * 1024))
  end
end

-- Find all images in site
local function find_images(dir)
  dir = dir or "."
  local images = {}

  for ext, _ in pairs(supported_formats) do
    local pattern = string.format("%s/**/*.%s", dir, ext)
    local found = hyde.fs.glob(pattern)
    for _, file in ipairs(found) do
      table.insert(images, file)
    end
  end

  return images
end

-- Analyze image
local function analyze_image(path)
  local size = get_file_size(path)
  local ext = path:match("%.([^%.]+)$"):lower()

  local analysis = {
    path = path,
    ext = ext,
    size = size,
    size_formatted = format_bytes(size),
    needs_optimization = size > 100 * 1024, -- Over 100KB
    recommendations = {}
  }

  -- Size recommendations
  if size > 1024 * 1024 then
    table.insert(analysis.recommendations, "File is very large (>1MB) - consider resizing")
  elseif size > 500 * 1024 then
    table.insert(analysis.recommendations, "File is large (>500KB) - compression recommended")
  end

  -- Format recommendations
  if ext == "png" and size > 100 * 1024 then
    table.insert(analysis.recommendations, "Consider converting to JPG for photos")
  end

  if ext == "jpg" or ext == "jpeg" then
    table.insert(analysis.recommendations, "Consider WebP format for better compression")
  end

  return analysis
end

-- Register analyze command
hyde.commands.register("image-optimizer:analyze", {
  description = "Analyze images and show optimization opportunities",
  run = function(args)
    if not args then
      hyde.log("error", "[image-optimizer] Missing arguments")
      return result_err("image-optimizer:analyze", "Missing arguments")
    end

    if not hyde.fs or not hyde.fs.glob then
      hyde.log("error", "[image-optimizer] File system API unavailable")
      return result_err("image-optimizer:analyze", "File system API unavailable")
    end

    local target = args.dir or "."
    local images = find_images(target)

    hyde.log("info", string.format("[image-optimizer] Analyzing %d images", #images))
    if hyde.ui and hyde.ui.console and hyde.ui.console.log then
      hyde.ui.console.log(string.format("🖼️  Analyzing %d images...\n", #images))
    end

    local total_size = 0
    local large_images = 0

    for _, image in ipairs(images) do
      local analysis = analyze_image(image)
      total_size = total_size + analysis.size

      if #analysis.recommendations > 0 then
        large_images = large_images + 1
        if hyde.ui and hyde.ui.console and hyde.ui.console.log then
          hyde.ui.console.log(string.format("📸 %s (%s)", image, analysis.size_formatted))
          for _, rec in ipairs(analysis.recommendations) do
            hyde.ui.console.log(string.format("   💡 %s", rec))
          end
          hyde.ui.console.log("")
        end
      end
    end

    -- Summary
    hyde.log("info", string.format("[image-optimizer] Found %d images needing optimization out of %d total", large_images, #images))
    if hyde.ui and hyde.ui.console and hyde.ui.console.log then
      hyde.ui.console.log("📊 Summary:")
      hyde.ui.console.log(string.format("   Total images: %d", #images))
      hyde.ui.console.log(string.format("   Total size: %s", format_bytes(total_size)))
      hyde.ui.console.log(string.format("   Need optimization: %d", large_images))

      if large_images > 0 then
        hyde.ui.console.log("\n💡 Run 'image-optimizer:optimize' to compress images")
      else
        hyde.ui.console.log("\n✅ All images are optimized!")
      end
    end

    return result_ok("image-optimizer:analyze", {
      total_images = #images,
      total_size = total_size,
      need_optimization = large_images
    })
  end
})

-- Register optimize command
hyde.commands.register("image-optimizer:optimize", {
  description = "Optimize images (requires external tools)",
  run = function(args)
    hyde.log("info", "[image-optimizer] Optimize command called")
    if hyde.ui and hyde.ui.console and hyde.ui.console.log then
      hyde.ui.console.log("🔧 Image optimization requires external tools:")
      hyde.ui.console.log("")
      hyde.ui.console.log("   For JPG/PNG: Install ImageMagick")
      hyde.ui.console.log("   $ brew install imagemagick")
      hyde.ui.console.log("")
      hyde.ui.console.log("   For WebP: Install cwebp")
      hyde.ui.console.log("   $ brew install webp")
      hyde.ui.console.log("")
      hyde.ui.console.log("   Then use Hyde's exec permission to run:")
      hyde.ui.console.log("   $ mogrify -strip -interlace Plane -quality 85 *.jpg")
      hyde.ui.console.log("")
      hyde.ui.console.log("⚠️  Full optimization automation coming in v1.1!")
    end
    return result_ok("image-optimizer:optimize", { status = "info_displayed" })
  end
})

-- Register webp command
hyde.commands.register("image-optimizer:webp", {
  description = "Convert images to WebP format",
  run = function(args)
    hyde.log("info", "[image-optimizer] WebP command called")
    if hyde.ui and hyde.ui.console and hyde.ui.console.log then
      hyde.ui.console.log("🖼️  WebP conversion:")
      hyde.ui.console.log("   Install cwebp: brew install webp")
      hyde.ui.console.log("   Convert: cwebp -q 80 input.jpg -o output.webp")
      hyde.ui.console.log("")
      hyde.ui.console.log("⚠️  Automated conversion coming in v1.1!")
    end
    return result_ok("image-optimizer:webp", { status = "info_displayed" })
  end
})

hyde.log("info", "Image Optimizer plugin ready - Use 'image-optimizer:analyze'")
