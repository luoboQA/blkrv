// BLKRv monitor demo
//
// 在 shell 中运行 `mon` 后:
//   1. open_monitor() 让 CPU 开始把每个时钟周期的执行信息写入宿主机 data.txt;
//   2. 执行一段有界的整数运算 (避免像交互式命令那样把等待输入的空闲周期也写进去);
//   3. close_monitor() 写入统计汇总。
//
// 然后回到宿主机执行 `make vis file_path=./data.txt` 即可查看图表。

#include "blkrv.h"

int main(int argc, char* argv[]) {
    (void)argc;
    (void)argv;

    print("monitor demo: start (writing data.txt)\n");

    open_monitor();

    volatile uint32_t acc = 0;
    for (uint32_t i = 0; i < 2000; i++) {
        acc = acc + i * 3u + (acc >> 2);
        if ((i & 0x3ffu) == 0) acc ^= 0x5a5a5a5au;
    }

    close_monitor();

    print("monitor demo: done, data.txt is ready\n");
    return 0;
}
