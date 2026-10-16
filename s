[33mcommit c500855e7def6d73e8742df5bd10699a523fca40[m[33m ([m[1;36mHEAD[m[33m -> [m[1;32mmain[m[33m, [m[1;31morigin/main[m[33m)[m
Author: PauloHSilva1 <paulohsilva.engcomp@gmail.com>
Date:   Wed Oct 14 15:52:09 2026 -0300

    primeiro commit

[1mdiff --git a/Core/App/adc_manager.c b/Core/App/adc_manager.c[m
[1mnew file mode 100644[m
[1mindex 0000000..7304ff4[m
[1m--- /dev/null[m
[1m+++ b/Core/App/adc_manager.c[m
[36m@@ -0,0 +1,148 @@[m
[32m+[m[32m/*[m
[32m+[m[32m * adc_manager.c[m
[32m+[m[32m *[m
[32m+[m[32m *  Created on: Jan 26, 2026[m
[32m+[m[32m *      Author: diogo[m
[32m+[m[32m */[m
[32m+[m[32m#include "app_data.h"[m
[32m+[m[32m#include "adc_manager.h"[m
[32m+[m
[32m+[m[32mextern ADC_HandleTypeDef hadc1;[m
[32m+[m[32m#define K0 0.0224719[m
[32m+[m[32m#define K1 0.0224719[m
[32m+[m[32m#define K2 0.0224719[m
[32m+[m[32m#define K3 0.0224719[m
[32m+[m[32m#define K4 0.0224719[m
[32m+[m
[32m+[m[32m#define ADC_CHANNEL_COUNT    13[m
[32m+[m
[32m+[m[32m// ===== DMA BUFFERS =====[m
[32m+[m
[32m+[m
[32m+[m[32muint16_t adcBuffer[ADC_CHANNEL_COUNT];[m
[32m+[m[32muint8_t muxState=0;[m
[32m+[m
[32m+[m[32m// ================= START ALL ADCs =================[m
[32m+[m
[32m+[m[32mvoid ADC_Manager_Start()[m
[32m+[m[32m{[m
[32m+[m[32m    /* Calibracao ADC */[m
[32m+[m[32m   // HAL_ADCEx_Calibration_Start(&hadc1);[m
[32m+[m
[32m+[m[32m    /* Start DMA */[m
[32m+[m[32m    HAL_ADC_Start_DMA(&hadc1,[m
[32m+[m[32m                      (uint32_t*)adcBuffer,[m
[32m+[m[32m                      ADC_CHANNEL_COUNT);[m
[32m+[m
[32m+[m[32m    /* Start Timer Trigger */[m
[32m+[m[32m    HAL_TIM_Base_Start(&htim8);[m
[32m+[m
[32m+[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m// ================= DMA CALLBACK =================[m
[32m+[m
[32m+[m[32mvoid HAL_ADC_ConvCpltCallback(ADC_HandleTypeDef *hadc)[m
[32m+[m[32m{[m
[32m+[m[32m    // Signal ADC task when DMA completes a sequence[m
[32m+[m[32m   // osSemaphoreRelease(adcSemHandle);[m
[32m+[m	[32mADC_ProcessData(muxState);[m
[32m+[m	[32mSetNextMuxState();[m
[32m+[m
[32m+[m[32m}[m
[32m+[m
[32m+[m
[32m+[m[32m// ================= RAW TO VOLTAGE =================[m
[32m+[m
[32m+[m[32mfloat ADC_RawToVoltage(uint16_t raw)[m
[32m+[m[32m{[m
[32m+[m[32m    return (3.3f * raw) / 4095.0f;   // 12-bit ADC[m
[32m+[m[32m}[m
[32m+[m
[32m+[m
[32m+[m[32m// ================= ADC PROCESSING TASK =================[m
[32m+[m
[32m+[m[32mvoid SetNextMuxState(void)[m
[32m+[m[32m{[m
[32m+[m[32m    muxState = (muxState + 1) % 4;[m
[32m+[m
[32m+[m[32m    switch(muxState)[m
[32m+[m[32m    {[m
[32m+[m[32m        case 0:[m
[32m+[m[32m            HAL_GPIO_WritePin(SEL0_GPIO_Port, SEL0_Pin, GPIO_PIN_RESET);[m
[32m+[m[32m            HAL_GPIO_WritePin(SEL1_GPIO_Port, SEL1_Pin, GPIO_PIN_RESET);[m
[32m+[m[32m            break;[m
[32m+[m
[32m+[m[32m        case 1:[m
[32m+[m[32m            HAL_GPIO_WritePin(SEL0_GPIO_Port, SEL0_Pin, GPIO_PIN_SET);[m
[32m+[m[32m            HAL_GPIO_WritePin(SEL1_GPIO_Port, SEL1_Pin, GPIO_PIN_RESET);[m
[32m+[m[32m            break;[m
[32m+[m
[32m+[m[32m        case 2:[m
[32m+[m[32m            HAL_GPIO_WritePin(SEL0_GPIO_Port, SEL0_Pin, GPIO_PIN_RESET);[m
[32m+[m[32m            HAL_GPIO_WritePin(SEL1_GPIO_Port, SEL1_Pin, GPIO_PIN_SET);[m
[32m+[m[32m            break;[m
[32m+[m
[32m+[m[41m    [m	[32mcase 3:[m
[32m+[m
[32m+[m[41m    [m		[32mHAL_GPIO_WritePin(SEL0_GPIO_Port, SEL0_Pin, GPIO_PIN_SET);[m
[32m+[m[41m    [m		[32mHAL_GPIO_WritePin(SEL1_GPIO_Port, SEL1_Pin, GPIO_PIN_SET);[m
[32m+[m[41m    [m	[32mbreak;[m
[32m+[m
[32m+[m[32m    }[m
[32m+[m[32m}[m
[32m+[m
[32m+[m
[32m+[m
[32m+[m
[32m+[m[32m//map the signals to proper variables[m
[32m+[m[32mvoid ADC_ProcessData(uint8_t muxState)[m
[32m+[m[32m{[m
[32m+[m[32m    adcData.analogSpare3 = ADC_RawToVoltage(adcBuffer[0]);[m
[32m+[m[32m    adcData.analogSpare2 = ADC_RawToVoltage(adcBuffer[3]);[m
[32m+[m[32m    adcData.analogSpare1 = ADC_RawToVoltage(adcBuffer[2]);[m
[32m+[m[32m    adcData.analogSpare4 = ADC_RawToVoltage(adcBuffer[1]);[m
[32m+[m
[32m+[m[32m    switch(muxState)[m
[32m+[m[32m    {[m
[32m+[m[32m        case 0:[m
[32m+[m[32m            adcData.smartswitch1_current[0] = adcBuffer[4];[m
[32m+[m[32m            adcData.smartswitch2_current[0] = adcBuffer[5];[m
[32m+[m[32m            adcData.smartswitch4_current[0] = adcBuffer[6];[m
[32m+[m[32m            adcData.smartswitch5[0]         = adcBuffer[7];[m
[32m+[m[32m            adcData.smartswitch6[0]         = adcBuffer[8];[m
[32m+[m[32m            adcData.sensorCurrent           = adcBuffer[9];[m
[32m+[m[32m            adcData.smartswitch3_current[0] = adcBuffer[10];[m
[32m+[m[32m            break;[m
[32m+[m
[32m+[m[32m        case 1:[m
[32m+[m[32m            adcData.smartswitch1_current[1] = adcBuffer[4];[m
[32m+[m[32m            adcData.smartswitch2_current[1] = adcBuffer[5];[m
[32m+[m[32m            adcData.smartswitch4_current[1] = adcBuffer[6];[m
[32m+[m[32m            adcData.smartswitch5[1]         = adcBuffer[7];[m
[32m+[m[32m            adcData.smartswitch6[1]         = adcBuffer[8];[m
[32m+[m[32m            adcData.smartswitch3_current[1] = adcBuffer[10];[m
[32m+[m[32m            break;[m
[32m+[m
[32m+[m[32m        case 2:[m
[32m+[m[32m            adcData.smartswitch1_voltage = adcBuffer[4];[m
[32m+[m[32m            adcData.smartswitch2_voltage = adcBuffer[5];[m
[32m+[m[32m            adcData.smartswitch4_voltage = adcBuffer[6];[m
[32m+[m[32m            adcData.smartswitch5[2]      = adcBuffer[7];[m
[32m+[m[32m            adcData.smartswitch6[2]      = adcBuffer[8];[m
[32m+[m[32m            adcData.smartswitch3_voltage = adcBuffer[10];[m
[32m+[m[32m            break;[m
[32m+[m
[32m+[m[32m        case 3:[m
[32m+[m[32m            adcData.smartswitch1_temp = adcBuffer[4];[m
[32m+[m[32m            adcData.smartswitch2_temp = adcBuffer[5];[m
[32m+[m[32m            adcData.smartswitch4_temp = adcBuffer[6];[m
[32m+[m[32m            adcData.smartswitch5[3]   = adcBuffer[7];[m
[32m+[m[32m            adcData.smartswitch6[3]   = adcBuffer[8];[m
[32m+[m[32m            adcData.smartswitch3_temp = adcBuffer[10];[m
[32m+[m[32m            break;[m
[32m+[m[32m    }[m
[32m+[m[32m}[m
[32m+[m
[32m+[m
[32m+[m
[1mdiff --git a/Core/App/adc_manager.h b/Core/App/adc_manager.h[m
[1mnew file mode 100644[m
[1mindex 0000000..c115293[m
[1m--- /dev/null[m
[1m+++ b/Core/App/adc_manager.h[m
[36m@@ -0,0 +1,30 @@[m
[32m+[m[32m/*[m
[32m+[m[32m * adc_manager.h[m
[32m+[m[32m *[m
[32m+[m[32m *  Created on: Jan 26, 2026[m
[32m+[m[32m *      Author: diogo[m
[32m+[m[32m */[m
[32m+[m[32m#include "app_data.h"[m
[32m+[m[32m#include "dma.h"[m
[32m+[m[32m#include "adc.h"[m
[32m+[m[32m#include "tim.h"[m
[32m+[m
[32m+[m[32m#ifndef APP_ADC_MANAGER_H_[m
[32m+[m[32m#define APP_ADC_MANAGER_H_[m
[32m+[m
[32m+[m
[32m+[m[32m// ===== RTOS SEMAPHORE (CREATED BY CUBEMX) =====[m
[32m+[m
[32m+[m[32mextern osSemaphoreId_t adcSemHandle;[m
[32m+[m
[32m+[m[32m// ===== PUBLIC FUNCTIONS =====[m
[32m+[m
[32m+[m[32mvoid ADC_Manager_Start();[m
[32m+[m[32mvoid ADCTask();[m
[32m+[m[32mvoid ADC_ProcessData(uint8_t muxState);[m
[32m+[m
[32m+[m[32m// Utility[m
[32m+[m[32mfloat ADC_RawToVoltage(uint16_t raw);[m
[32m+[m
[32m+[m
[32m+[m[32m#endif /* APP_ADC_MANAGER_H_ */[m
[1mdiff --git a/Core/App/app_data.c b/Core/App/app_data.c[m
[1mnew file mode 100644[m
[1mindex 0000000..20098c9[m
[1m--- /dev/null[m
[1m+++ b/Core/App/app_data.c[m
[36m@@ -0,0 +1,30 @@[m
[32m+[m[32m/*[m
[32m+[m[32m * app_data.c[m
[32m+[m[32m *[m
[32m+[m[32m *  Created on: Jan 25, 2026[m
[32m+[m[32m *      Author: diogo[m
[32m+[m[32m */