#!/bin/bash
echo "Проверяю папку $1"
if ls "$1"; then 
	echo "Папка '$1' доступна"
	exit 0
else
	echo "Ошибка"
	exit 1
fi
