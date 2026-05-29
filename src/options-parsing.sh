#!/bin/bash
# parse_options.sh - ручной парсинг опций в стиле POSIX
# Поддерживаемые однобуквенные опции: a, b, c, h, v (без аргументов)
# Объединение флагов: -abc = -a -b -c
# После -- всё считается неопциональными аргументами

set -o nounset

SUPPORTED="abchv"          # разрешённые опции
end_of_opts=0
opts=""                    # накопление встреченных опций
args=""                    # накопление неопциональных аргументов (строкой, не массивом)

while [[ $# -gt 0 ]]; do
    if [[ $end_of_opts -eq 1 ]]; then
        args="$args $1"
        shift
        continue
    fi

    case "$1" in
        --)
            end_of_opts=1
            shift
            ;;
        -)
            # одиночный дефис - не опция
            args="$args $1"
            shift
            ;;
        --*)
            # длинные опции не поддерживаем
            echo "Ошибка: неизвестная опция $1" >&2
            exit 1
            ;;
        -*)
            # группа однобуквенных флагов (например, -abc)
            flags="${1:1}"
            for (( i=0; i<${#flags}; i++ )); do
                opt="${flags:$i:1}"
                if [[ "$SUPPORTED" == *"$opt"* ]]; then
                    opts="$opts $opt"
                else
                    echo "Ошибка: неизвестная опция -$opt" >&2
                    exit 1
                fi
            done
            shift
            ;;
        *)
            # неопциональный аргумент
            args="$args $1"
            shift
            ;;
    esac
done

# Убираем начальный пробел
opts="${opts# }"
args="${args# }"

echo "Опции: $opts"
echo "Аргументы: $args"
