
# 实验 5：STM32 PWM 呼吸灯

来自微信提交的 CubeIDE / Keil 工程压缩包。保留本人编写的应用代码与工程配置，STM32 HAL 驱动库（`Drivers/`）和编译产物未收录；如需编译，请用 STM32CubeMX 按 `5.ioc` 重新生成驱动库。

- `Core/Src/main.c`：TIM3 PWM 输出、按键切换固定占空比与呼吸灯模式
- `5.ioc` / `.mxproject`：CubeMX 配置
- `MDK-ARM/`：Keil 工程文件与启动代码
