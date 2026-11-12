param([string]$In, [string]$Out)
# Use: powershell -ExecutionPolicy Bypass -File scripts/cut_card.ps1 -In <full path of UI_References/X.png> -Out <full path of art/icons/worlds/Y.png>
# Cuts away everything outside a world card's frame: flood fill from the picture's edges through background
# pixels (neutral grey, or the white/pink glow: G > 140), stopping at the frame's dark purple outline.
# Then crops to what's left and makes it 512x512.
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Drawing; using System.Drawing.Imaging; using System.Collections.Generic;
public static class Cut {
  public static string Run(string inPath, string outPath) {
    var src0 = new Bitmap(inPath);
    var src = new Bitmap(src0.Width, src0.Height, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(src)) g.DrawImage(src0, 0, 0, src0.Width, src0.Height);
    src0.Dispose();
    int w = src.Width, h = src.Height;
    var data = src.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
    var px = new int[w * h];
    System.Runtime.InteropServices.Marshal.Copy(data.Scan0, px, 0, px.Length);
    Func<int, bool> outside = c => {
      int r = (c >> 16) & 255, gg = (c >> 8) & 255, b = c & 255;
      int mx = Math.Max(r, Math.Max(gg, b)), mn = Math.Min(r, Math.Min(gg, b));
      return (mx - mn < 16) || gg > 140;
    };
    var gone = new bool[w * h];
    var q = new Queue<int>();
    for (int x = 0; x < w; x++) { q.Enqueue(x); q.Enqueue((h - 1) * w + x); }
    for (int y = 0; y < h; y++) { q.Enqueue(y * w); q.Enqueue(y * w + w - 1); }
    while (q.Count > 0) {
      int i = q.Dequeue();
      if (gone[i] || !outside(px[i])) continue;
      gone[i] = true;
      int x = i % w, y = i / w;
      if (x > 0) q.Enqueue(i - 1); if (x < w - 1) q.Enqueue(i + 1);
      if (y > 0) q.Enqueue(i - w); if (y < h - 1) q.Enqueue(i + w);
    }
    int minX = w, minY = h, maxX = 0, maxY = 0, kept = 0;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int i = y * w + x;
      if (gone[i]) { px[i] = 0; continue; }
      kept++;
      // Soft edge: a kept pixel touching the cut-away part is half see-through.
      bool edge = (x > 0 && gone[i - 1]) || (x < w - 1 && gone[i + 1]) || (y > 0 && gone[i - w]) || (y < h - 1 && gone[i + w]);
      if (edge) px[i] = (px[i] & 0xFFFFFF) | (128 << 24);
      if (x < minX) minX = x; if (x > maxX) maxX = x; if (y < minY) minY = y; if (y > maxY) maxY = y;
    }
    System.Runtime.InteropServices.Marshal.Copy(px, 0, data.Scan0, px.Length);
    src.UnlockBits(data);
    var dst = new Bitmap(512, 512, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(dst)) {
      g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
      g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality;
      g.CompositingMode = System.Drawing.Drawing2D.CompositingMode.SourceCopy;
      using (var attr = new ImageAttributes()) {
        attr.SetWrapMode(System.Drawing.Drawing2D.WrapMode.TileFlipXY);
        g.DrawImage(src, new Rectangle(0, 0, 512, 512), minX, minY, maxX - minX + 1, maxY - minY + 1, GraphicsUnit.Pixel, attr);
      }
    }
    dst.Save(outPath, ImageFormat.Png);
    src.Dispose(); dst.Dispose();
    return "kept " + (100.0 * kept / (w * h)).ToString("F1") + "% box " + minX + "," + minY + "-" + maxX + "," + maxY + " of " + w + "x" + h;
  }
}
"@
Write-Host ([Cut]::Run($In, $Out))
