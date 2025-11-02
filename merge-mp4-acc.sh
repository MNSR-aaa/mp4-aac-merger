#!/bin/bash

INPUT_DIR="$1"
OUTPUT_DIR="$2"

# Проверяем существование входной директории
if [[ ! -d "$INPUT_DIR" ]]; then
    echo "Ошибка: Входная директория '$INPUT_DIR' не существует"
    exit 1
fi

# Создаем выходную директорию
mkdir -p "$OUTPUT_DIR"

# Переходим во входную директорию
cd "$INPUT_DIR" || exit 1

# Получаем список уникальных номеров серий
episodes=$(find . -maxdepth 1 -type f \( -name "*.mp4" -o -name "*.aac" \) | grep -oE '[0-9]{2}' | sort -u)

# Обрабатываем каждую серию
for episode in $episodes; do
    echo "Обрабатываю серию $episode..."
    
    # Находим видео и аудио файлы
    video_file=$(find . -maxdepth 1 -name "*${episode}*.mp4" -type f | head -1)
    audio_file=$(find . -maxdepth 1 -name "*${episode}*.aac" -type f | head -1)
    
    if [[ -n "$video_file" && -n "$audio_file" ]]; then
        output_file="${OUTPUT_DIR}/${episode}.mp4"
        
        echo "Объединяю: $(basename "$video_file") + $(basename "$audio_file")"
        
        ffmpeg -i "$video_file" -i "$audio_file" \
               -c:v copy -c:a aac \
               -map 0:v:0 -map 1:a:0 \
               "$output_file" -y
        
        if [[ $? -eq 0 ]]; then
            echo "Создан: $(basename "$output_file")"
        else
            echo "Ошибка при создании: $(basename "$output_file")"
        fi
    else
    
        echo "Пропущена серия $episode - не найдены файлы"
    fi
    echo
done
