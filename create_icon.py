#!/usr/bin/env python3
"""
生成 Claude Code API Key 工具的图标
使用纯 Python 创建 PNG 文件（无需外部依赖）
"""
import struct
import zlib
import os

def create_png(width, height, pixels, filepath):
    """创建 PNG 文件"""
    def chunk(chunk_type, data):
        c = chunk_type + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)

    # IHDR
    ihdr = struct.pack('>IIBBBBB', width, height, 8, 6, 0, 0, 0)  # 8-bit RGBA

    # IDAT - 图像数据
    raw_data = b''
    for y in range(height):
        raw_data += b'\x00'  # filter byte
        for x in range(width):
            idx = (y * width + x) * 4
            raw_data += bytes(pixels[idx:idx+4])

    idat = zlib.compress(raw_data)

    # PNG 文件
    png = b'\x89PNG\r\n\x1a\n'
    png += chunk(b'IHDR', ihdr)
    png += chunk(b'IDAT', idat)
    png += chunk(b'IEND', b'')

    with open(filepath, 'wb') as f:
        f.write(png)

def draw_rounded_rect(pixels, width, height, x1, y1, x2, y2, color, radius):
    """绘制圆角矩形"""
    r, g, b, a = color
    for y in range(y1, y2):
        for x in range(x1, x2):
            if 0 <= x < width and 0 <= y < height:
                # 检查是否在圆角区域内
                in_rect = True
                # 左上角
                if x < x1 + radius and y < y1 + radius:
                    dx, dy = x - (x1 + radius), y - (y1 + radius)
                    if dx*dx + dy*dy > radius*radius:
                        in_rect = False
                # 右上角
                elif x >= x2 - radius and y < y1 + radius:
                    dx, dy = x - (x2 - radius - 1), y - (y1 + radius)
                    if dx*dx + dy*dy > radius*radius:
                        in_rect = False
                # 左下角
                elif x < x1 + radius and y >= y2 - radius:
                    dx, dy = x - (x1 + radius), y - (y2 - radius - 1)
                    if dx*dx + dy*dy > radius*radius:
                        in_rect = False
                # 右下角
                elif x >= x2 - radius and y >= y2 - radius:
                    dx, dy = x - (x2 - radius - 1), y - (y2 - radius - 1)
                    if dx*dx + dy*dy > radius*radius:
                        in_rect = False

                if in_rect:
                    idx = (y * width + x) * 4
                    pixels[idx] = r
                    pixels[idx+1] = g
                    pixels[idx+2] = b
                    pixels[idx+3] = a

def draw_circle(pixels, width, height, cx, cy, radius, color):
    """绘制圆形"""
    r, g, b, a = color
    for y in range(max(0, cy-radius), min(height, cy+radius+1)):
        for x in range(max(0, cx-radius), min(width, cx+radius+1)):
            dx, dy = x - cx, y - cy
            if dx*dx + dy*dy <= radius*radius:
                idx = (y * width + x) * 4
                pixels[idx] = r
                pixels[idx+1] = g
                pixels[idx+2] = b
                pixels[idx+3] = a

def draw_rect(pixels, width, height, x1, y1, x2, y2, color):
    """绘制矩形"""
    r, g, b, a = color
    for y in range(max(0, y1), min(height, y2)):
        for x in range(max(0, x1), min(width, x2)):
            idx = (y * width + x) * 4
            pixels[idx] = r
            pixels[idx+1] = g
            pixels[idx+2] = b
            pixels[idx+3] = a

def create_icon(size, filepath):
    """创建应用图标"""
    # RGBA 像素数组
    pixels = [0] * (size * size * 4)

    # 背景色 - 渐变蓝紫色
    for y in range(size):
        for x in range(size):
            idx = (y * size + x) * 4
            # 渐变：从左上到右下
            t = (x + y) / (2 * size)
            r = int(66 + (102 - 66) * t)   # 66 -> 102
            g = int(133 + (126 - 133) * t)  # 133 -> 126
            b = int(244 + (235 - 244) * t)  # 244 -> 235
            pixels[idx] = r
            pixels[idx+1] = g
            pixels[idx+2] = b
            pixels[idx+3] = 255

    # 绘制圆角背景
    margin = size // 10
    radius = size // 5
    draw_rounded_rect(pixels, size, size, margin, margin, size-margin, size-margin, (66, 133, 244, 255), radius)

    # 重新绘制渐变背景（在圆角矩形内）
    for y in range(margin, size-margin):
        for x in range(margin, size-margin):
            idx = (y * size + x) * 4
            if pixels[idx+3] == 255:  # 只在圆角矩形内
                t = (x + y) / (2 * size)
                r = int(66 + (80 - 66) * t)
                g = int(133 + (150 - 133) * t)
                b = int(244 + (255 - 244) * t)
                pixels[idx] = r
                pixels[idx+1] = g
                pixels[idx+2] = b

    # 绘制钥匙图标
    cx, cy = size // 2, size // 2
    key_size = size // 3

    # 钥匙头部 - 大圆环
    outer_r = key_size // 2
    inner_r = key_size // 3
    draw_circle(pixels, size, size, cx, cy - key_size//4, outer_r, (255, 255, 255, 255))
    draw_circle(pixels, size, size, cx, cy - key_size//4, inner_r, (66, 133, 244, 255))

    # 钥匙柄
    shaft_width = key_size // 6
    draw_rect(pixels, size, size,
              cx - shaft_width//2, cy - key_size//4 + inner_r,
              cx + shaft_width//2, cy + key_size//2,
              (255, 255, 255, 255))

    # 钥匙齿 - 3个小突起
    tooth_width = key_size // 4
    tooth_height = key_size // 8
    for i in range(3):
        ty = cy + key_size//4 + i * (key_size // 5)
        draw_rect(pixels, size, size,
                  cx + shaft_width//2, ty,
                  cx + shaft_width//2 + tooth_width, ty + tooth_height,
                  (255, 255, 255, 255))

    # 在钥匙头部添加 "API" 文字效果（用小方块模拟）
    # 添加一个小的 Claude 标志效果 - 星形
    star_cx, star_cy = cx, cy - key_size//4
    star_r = inner_r // 2
    for angle_deg in range(0, 360, 45):
        import math
        angle = math.radians(angle_deg)
        sx = int(star_cx + star_r * math.cos(angle))
        sy = int(star_cy + star_r * math.sin(angle))
        draw_circle(pixels, size, size, sx, sy, max(2, size//80), (255, 200, 50, 255))

    # 保存
    create_png(size, size, pixels, filepath)
    print(f"Created: {filepath} ({size}x{size})")

# 生成所有尺寸的图标
iconset_dir = '/tmp/ClaudeCodeAPIKeyTool.iconset'
os.makedirs(iconset_dir, exist_ok=True)

sizes = [16, 32, 64, 128, 256, 512, 1024]
for s in sizes:
    create_icon(s, f'{iconset_dir}/icon_{s}x{s}.png')
    if s <= 512:
        create_icon(s*2, f'{iconset_dir}/icon_{s}x{s}@2x.png')

print("\nAll icon sizes created!")
print(f"Iconset directory: {iconset_dir}")
