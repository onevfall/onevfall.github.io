#!/bin/bash

# 设置输入和输出质量参数
CRF=28
PRESET="veryslow"

# 设置输入和输出目录
INPUT_DIR="teaser_new"
# INPUT_DIR="teaser"
OUTPUT_DIR="${INPUT_DIR}_compressed"
TARGET_FPS=16  # 添加目标帧率设置

# 创建压缩文件输出目录
mkdir -p "${OUTPUT_DIR}"

# 遍历目录中的所有视频文件
for video in "${INPUT_DIR}"/*.mp4; do
    # 获取文件名（不包含路径）
    filename=$(basename "${video}")
    
    echo "Processing: ${filename}"
    
    # 设置输出文件路径（保持原文件名）
    output_file="${OUTPUT_DIR}/${filename}"
    
    echo "Input: ${video}"
    echo "Output: ${output_file}"
    
    # 使用ffmpeg进行帧率转换和压缩
    ffmpeg -i "${video}" \
           -c:v libx264 \
           -preset "${PRESET}" \
           -crf "${CRF}" \
           -vf "setpts=PTS*8/${TARGET_FPS}" \
           -r ${TARGET_FPS} \
           -c:a aac \
           -af "atempo=${TARGET_FPS}/8" \
           -b:a 96k \
           -movflags +faststart \
           "${output_file}"
    # 检查ffmpeg是否成功
    if [ $? -eq 0 ]; then
        # 获取原始和压缩后的文件大小
        original_size=$(stat -f %z "${video}")
        compressed_size=$(stat -f %z "${output_file}")
        
        # 计算压缩率
        compression_ratio=$(echo "scale=2; $compressed_size * 100 / $original_size" | bc)
        
        echo "Successfully compressed: ${filename}"
        echo "Original size: $(($original_size/1024/1024))MB"
        echo "Compressed size: $(($compressed_size/1024/1024))MB"
        echo "Compression ratio: ${compression_ratio}%"
        echo "------------------------"
    else
        echo "Error compressing: ${filename}"
        echo "------------------------"
    fi
done

echo "Compression completed!"