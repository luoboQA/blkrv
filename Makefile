# === BLKRv 顶层 Makefile: 编排 + 执行 ===

BACKEND ?= verilog
ENABLE_GPU ?= 0
FILE_PATH ?= ../data.txt
# 可视化使用的数据文件 (模拟器运行目录是 rtl/, 默认写到项目根目录 data.txt)
file_path ?= ./data.txt
# 自动定位 verilator 头文件目录, 不再写死某台机器上的路径
VERILATOR_ROOT ?= $(shell verilator --getenv VERILATOR_ROOT 2>/dev/null)
SYSPATH ?= $(VERILATOR_ROOT)/include

# 传递给子 make 的变量
export BACKEND
export ENABLE_GPU
export SYSPATH

# ---------------- 编译 ----------------

compile: compile-os compile-rtl

compile-os:
	@make -C ./os

compile-rtl:
	@make -C ./rtl

# ---------------- 运行 ----------------

run: compile loadmem
	@cd rtl && ./build/dist/BLKRv $(FILE_PATH)

# ---------------- 设备镜像加载 ----------------

loadmem: compile-rtl-mkutils mkbios prepare-devices
	@./rtl/build/dist/manage_mem -src ./rtl/build/bios/bios.o -tar ./rtl/devices/bios \
		-src_start 52 -src_end 1139 -tar_start 0 -tar_end 1087
	@./rtl/build/dist/manage_mem -src ./os/build/boot/bootsect.o -tar ./rtl/devices/flash \
		-src_start 52 -src_end 563 -tar_start 0 -tar_end 511
	@./rtl/build/dist/manage_mem -src ./os/build/init/sysimg -tar ./rtl/devices/flash \
		-src_start 0 -src_end 1048576 -tar_start 512 -tar_end 1049088

# 设备镜像文件不随仓库分发, 首次运行时创建为对应大小的空文件
prepare-devices:
	@mkdir -p ./rtl/devices
	@[ -f ./rtl/devices/bios ]  || truncate -s 1M   ./rtl/devices/bios
	@[ -f ./rtl/devices/flash ] || truncate -s 512M ./rtl/devices/flash

compile-rtl-mkutils:
	@make -C ./rtl mkutils

mkbios:
	@riscv32-unknown-elf-gcc -c ./rtl/asm/bios.s -o ./rtl/build/bios/bios.o -march=rv32i_zicsr

# ---------------- 可视化 ----------------

vis:
	@if [ -s "$(file_path)" ]; then \
		mkdir -p ./blkrvis/data; \
		cp "$(file_path)" ./blkrvis/data/data.txt; \
		echo "使用数据文件: $(file_path)"; \
	elif [ -s ./blkrvis/data/data.txt ]; then \
		echo "提示: $(file_path) 不存在, 使用 blkrvis/data/data.txt 中的示例数据"; \
	else \
		echo "错误: 找不到数据文件 $(file_path)"; \
		echo "请先运行模拟器, 在 shell 中执行 mon, 退出后再运行 make vis"; \
		exit 1; \
	fi
	@echo "可视化地址: http://localhost:8000"
	python3 -m http.server 8000 -d ./blkrvis

# ---------------- 清理 ----------------

clean:
	@make clean -C ./os
	@make clean -C ./rtl

.PHONY: run clean compile compile-os compile-rtl loadmem mkbios vis compile-rtl-mkutils prepare-devices
