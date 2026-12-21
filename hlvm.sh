#!/bin/bash 
set -e 

./build/hlvm "$1"
nasm -f elf64 build/out.asm -o build/out.o
ld build/out.o -o build/out 
./build/out