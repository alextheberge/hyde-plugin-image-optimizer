# Image Optimizer Plugin

Compress and optimize images for better site performance and faster load times.

## Features

- 📊 **Image Analysis** - Identify optimization opportunities
- 📏 **Size Reports** - See exactly how large your images are
- 💡 **Smart Recommendations** - Format and compression suggestions
- ⚡ **Performance Tips** - Best practices for web images
- 🎯 **Bulk Analysis** - Check entire image directories

## Installation

```bash
hyde plugins market install hyde.image-optimizer
```

## Usage

### Analyze Images

```bash
# Analyze all images in site
hyde plugins exec image-optimizer:analyze

# Analyze specific directory
hyde plugins exec image-optimizer:analyze --dir=assets/images
```

### Example Output

```
🖼️  Analyzing 15 images...

📸 assets/images/hero.jpg (1.2 MB)
   💡 File is very large (>1MB) - consider resizing
   💡 Consider WebP format for better compression

📸 assets/images/logo.png (450 KB)
   💡 File is large (>500KB) - compression recommended
   💡 Consider converting to JPG for photos

📊 Summary:
   Total images: 15
   Total size: 3.8 MB
   Need optimization: 5

💡 Run 'image-optimizer:optimize' to compress images
```

## Recommendations

### Image Sizes
- **Thumbnails**: < 50 KB
- **Content Images**: 100-200 KB
- **Hero Images**: 200-500 KB
- **Never**: > 1 MB

### Format Guidelines
- **Photos**: JPG or WebP (better compression)
- **Graphics/Icons**: PNG or SVG
- **Animations**: GIF or WebP
- **Transparency**: PNG or WebP

## Optimization Tips

### Manual Optimization

Until auto-optimization is available (v1.1), use these tools:

**ImageMagick (JPG/PNG):**
```bash
# Install
brew install imagemagick

# Optimize JPG (85% quality, progressive)
mogrify -strip -interlace Plane -quality 85 *.jpg

# Optimize PNG
mogrify -strip *.png
```

**WebP Conversion:**
```bash
# Install
brew install webp

# Convert to WebP
cwebp -q 80 input.jpg -o output.webp
```

**Resize Large Images:**
```bash
# Resize to max width 1920px
mogrify -resize 1920x\> *.jpg
```

### Responsive Images

Use responsive images in your HTML:

```html
<picture>
  <source srcset="hero.webp" type="image/webp">
  <source srcset="hero.jpg" type="image/jpeg">
  <img src="hero.jpg" alt="Hero image">
</picture>
```

## CI/CD Integration

Check image sizes in your build:

```yaml
# GitHub Actions
- name: Check Image Sizes
  run: |
    hyde plugins exec image-optimizer:analyze
    # Fail if large images found (optional)
```

## Permissions

This plugin requires:
- `log` - Write to logs
- `fs` - Read image files
- `ui` - Display analysis
- `exec` - Run optimization tools (future)

## Future Features (v1.1)

- ⚡ Automated compression
- 🔄 WebP conversion
- 📐 Automatic resizing
- 🎨 Format conversion
- 📦 Batch processing
- 💾 Backup originals

## License

MIT
