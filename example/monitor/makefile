# 监视器演示: 在指定区间内开启 monitor, 生成 blkrvis 使用的 data.txt
include ../rules.mk

all: mon

mon: src/main.c
	$(CC) $(CFLAGS) $< $(LDLIBS) $(LDFLAGS) -o $@

clean:
	rm -f mon

.PHONY: all clean
