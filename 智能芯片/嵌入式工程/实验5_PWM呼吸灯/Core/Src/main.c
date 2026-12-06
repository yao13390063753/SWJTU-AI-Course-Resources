#include "main.h"

/*
  ????? stm32f1xx_it.c ?? TIM3_IRQHandler ?? htim3 ???
  ??? 2 ??? TIM3?
*/
TIM_HandleTypeDef htim3;

/* ????? */
uint8_t duty = 50;

/* ????? */
uint8_t duty_table[5] = {0, 25, 50, 75, 100};
uint8_t duty_index = 2;

/* ????:0 = ?????;1 = ??? */
uint8_t work_mode = 0;

/* ????? */
uint8_t breath_duty = 0;
uint8_t breath_dir = 1;
uint32_t breath_tick = 0;

/* ???? */
void SystemClock_Config(void);
static void MX_GPIO_Init(void);
static void TIM1_PWM_Init(void);
void TIM1_SetDuty(uint8_t duty_percent);
void Key_CheckTask(void);
void Breath_Task(void);
void Error_Handler(void);

int main(void)
{
    HAL_Init();

    SystemClock_Config();

    MX_GPIO_Init();
    TIM1_PWM_Init();

    /* ????? 50% */
    TIM1_SetDuty(duty);

    while (1)
    {
        Key_CheckTask();

        if (work_mode == 1)
        {
            Breath_Task();
        }
    }
}

/* ????:72MHz */
void SystemClock_Config(void)
{
    RCC_OscInitTypeDef RCC_OscInitStruct = {0};
    RCC_ClkInitTypeDef RCC_ClkInitStruct = {0};

    RCC_OscInitStruct.OscillatorType = RCC_OSCILLATORTYPE_HSE;
    RCC_OscInitStruct.HSEState = RCC_HSE_ON;
    RCC_OscInitStruct.HSEPredivValue = RCC_HSE_PREDIV_DIV1;
    RCC_OscInitStruct.HSIState = RCC_HSI_ON;
    RCC_OscInitStruct.PLL.PLLState = RCC_PLL_ON;
    RCC_OscInitStruct.PLL.PLLSource = RCC_PLLSOURCE_HSE;
    RCC_OscInitStruct.PLL.PLLMUL = RCC_PLL_MUL9;

    if (HAL_RCC_OscConfig(&RCC_OscInitStruct) != HAL_OK)
    {
        Error_Handler();
    }

    RCC_ClkInitStruct.ClockType = RCC_CLOCKTYPE_HCLK |
                                  RCC_CLOCKTYPE_SYSCLK |
                                  RCC_CLOCKTYPE_PCLK1 |
                                  RCC_CLOCKTYPE_PCLK2;

    RCC_ClkInitStruct.SYSCLKSource = RCC_SYSCLKSOURCE_PLLCLK;
    RCC_ClkInitStruct.AHBCLKDivider = RCC_SYSCLK_DIV1;
    RCC_ClkInitStruct.APB1CLKDivider = RCC_HCLK_DIV2;
    RCC_ClkInitStruct.APB2CLKDivider = RCC_HCLK_DIV1;

    if (HAL_RCC_ClockConfig(&RCC_ClkInitStruct, FLASH_LATENCY_2) != HAL_OK)
    {
        Error_Handler();
    }
}

/* GPIO ??? */
static void MX_GPIO_Init(void)
{
    GPIO_InitTypeDef GPIO_InitStruct = {0};

    __HAL_RCC_AFIO_CLK_ENABLE();
    __HAL_RCC_GPIOB_CLK_ENABLE();
    __HAL_RCC_GPIOE_CLK_ENABLE();

    /*
      ?? JTAG,?? SWD ???
      PB13 ?? TIM1_CH1N ?????
    */
    __HAL_AFIO_REMAP_SWJ_NOJTAG();

    /*
      PB13:TIM1_CH1N,RGB_R,??????
    */
    GPIO_InitStruct.Pin = GPIO_PIN_13;
    GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
    HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);

    /*
      KB1:PE0,????,??????
    */
    GPIO_InitStruct.Pin = GPIO_PIN_0;
    GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
    GPIO_InitStruct.Pull = GPIO_PULLUP;
    HAL_GPIO_Init(GPIOE, &GPIO_InitStruct);
}

/*
  TIM1_CH1N ?? PWM ???:
  TIM1 ?? = 72MHz
  PSC = 71,???? = 1MHz
  ARR = 99,PWM?? = 100us = 0.1ms
  PB13 = TIM1_CH1N
*/
static void TIM1_PWM_Init(void)
{
    __HAL_RCC_TIM1_CLK_ENABLE();

    /*
      ?????,???
    */
    TIM1->CR1 = 0x0000;
    TIM1->CR2 = 0x0000;
    TIM1->SMCR = 0x0000;

    /*
      ????:
      72MHz / (71 + 1) = 1MHz
      ???? = 1us
    */
    TIM1->PSC = 71;

    /*
      PWM ??:
      (99 + 1) * 1us = 100us = 0.1ms
    */
    TIM1->ARR = 99;

    /*
      ????? 50,?? 50%
    */
    TIM1->CCR1 = 50;

    /*
      CH1 ??? PWM ?? 1
      OC1M = 110
      OC1PE = 1,?????
      CCMR1:
      bit6:4 = 110
      bit3 = 1
    */
    TIM1->CCMR1 &= ~(7 << 4);
    TIM1->CCMR1 |=  (6 << 4);
    TIM1->CCMR1 |=  TIM_CCMR1_OC1PE;

    /*
      ?? CH1N ??:
      CC1NE = 1
      PB13 ?? CH1N
    */
    TIM1->CCER |= TIM_CCER_CC1NE;

    /*
      ?????????:
      CC1NP = 0
      ????????????,???????? 1,?????????????
    */
    TIM1->CCER &= ~TIM_CCER_CC1NP;

    /*
      ????? TIM1 ??????? MOE
    */
    TIM1->BDTR |= TIM_BDTR_MOE;

    /*
      ?? ARR ???
    */
    TIM1->CR1 |= TIM_CR1_ARPE;

    /*
      ????????,????????
    */
    TIM1->EGR |= TIM_EGR_UG;

    /*
      ?? TIM1
    */
    TIM1->CR1 |= TIM_CR1_CEN;
}

/* ?? PWM ???:0~100% */
void TIM1_SetDuty(uint8_t duty_percent)
{
    if (duty_percent > 100)
    {
        duty_percent = 100;
    }

    /*
      ARR = 99,?? CCR1 = duty_percent ?:
      0 -> 0%
      25 -> 25%
      50 -> 50%
      100 -> ?? 100%
    */
    TIM1->CCR1 = duty_percent;
}

/*
  KB1 ????:
  ??:???????
  ???? 1 ?:????? / ???????
*/
void Key_CheckTask(void)
{
    uint8_t raw;
    uint32_t now;

    static uint8_t raw_old = GPIO_PIN_SET;
    static uint8_t stable_state = GPIO_PIN_SET;
    static uint32_t change_tick = 0;

    static uint32_t press_tick = 0;
    static uint8_t long_done = 0;

    now = HAL_GetTick();
    raw = HAL_GPIO_ReadPin(GPIOE, GPIO_PIN_0);

    /*
      ??????,????????
    */
    if (raw != raw_old)
    {
        raw_old = raw;
        change_tick = now;
    }

    /*
      ???? 40ms ?,?????????
    */
    if ((now - change_tick) >= 40)
    {
        if (stable_state != raw)
        {
            stable_state = raw;

            /*
              ????
            */
            if (stable_state == GPIO_PIN_RESET)
            {
                press_tick = now;
                long_done = 0;
            }

            /*
              ????
            */
            else
            {
                /*
                  ?????,????
                */
                if (long_done == 0)
                {
                    if (work_mode == 0)
                    {
                        duty_index++;

                        if (duty_index >= 5)
                        {
                            duty_index = 0;
                        }

                        duty = duty_table[duty_index];
                        TIM1_SetDuty(duty);
                    }
                }
            }
        }
    }

    /*
      ???? 1 ?,????
    */
    if ((stable_state == GPIO_PIN_RESET) && (long_done == 0))
    {
        if ((now - press_tick) >= 1000)
        {
            long_done = 1;

            if (work_mode == 0)
            {
                work_mode = 1;
                breath_duty = 0;
                breath_dir = 1;
                breath_tick = HAL_GetTick();
                TIM1_SetDuty(breath_duty);
            }
            else
            {
                work_mode = 0;
                duty_index = 2;
                duty = duty_table[duty_index];
                TIM1_SetDuty(duty);
            }
        }
    }
}

/*
  ???:
  ??? 0 -> 100 -> 0 ????
*/
void Breath_Task(void)
{
    uint32_t now;

    now = HAL_GetTick();

    /*
      ? 10ms ?? 1% ???
      0 ? 100 ? 1 ?,??????? 2 ?
    */
    if (now - breath_tick >= 10)
    {
        breath_tick = now;

        if (breath_dir == 1)
        {
            breath_duty++;

            if (breath_duty >= 100)
            {
                breath_duty = 100;
                breath_dir = 0;
            }
        }
        else
        {
            if (breath_duty > 0)
            {
                breath_duty--;
            }
            else
            {
                breath_duty = 0;
                breath_dir = 1;
            }
        }

        TIM1_SetDuty(breath_duty);
    }
}

/* ???? */
void Error_Handler(void)
{
    __disable_irq();

    while (1)
    {
    }
}

#ifdef USE_FULL_ASSERT
void assert_failed(uint8_t *file, uint32_t line)
{
}
#endif