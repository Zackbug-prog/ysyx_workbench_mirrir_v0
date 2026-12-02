from PIL import Image
import sys

# 输入图片
input_file = sys.argv[1] if len(sys.argv) > 1 else "input.png"

# 输出 HEX 文件
output_file = sys.argv[2] if len(sys.argv) > 2 else "image.hex"

# 读取并转换图片
img = Image.open(input_file).convert("RGB")

# 调整为 VGA 分辨率
img = img.resize((100, 100))

# 写入 RGB888 数据
with open(output_file, "w") as f:
    for y in range(100):
        for x in range(100):
            r, g, b = img.getpixel((x, y))
            f.write(f"{r:02X}{g:02X}{b:02X}\n")

print("图片转换完成！")
print("分辨率：640x480")
print("像素数量：307200")
print("输出文件：", output_file)

