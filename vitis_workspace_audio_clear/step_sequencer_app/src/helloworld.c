#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xstatus.h"
#include "xiic.h"
#include "sleep.h"

#define CODEC_I2C_ADDRESS 0x1A

#if defined(XPAR_AXI_IIC_0_DEVICE_ID)
#define IIC_DEVICE_ID XPAR_AXI_IIC_0_DEVICE_ID
#else
#error "XPAR_AXI_IIC_0_DEVICE_ID was not found"
#endif

#if defined(XPAR_STEP_AUDIO_CTRL_0_S00_AXI_BASEADDR)
#define AUDIO_BASEADDR XPAR_STEP_AUDIO_CTRL_0_S00_AXI_BASEADDR
#elif defined(XPAR_STEP_AUDIO_CTRL_0_BASEADDR)
#define AUDIO_BASEADDR XPAR_STEP_AUDIO_CTRL_0_BASEADDR
#else
#error "The step_audio_ctrl base address was not found"
#endif

#define REG_RUN      0x00U
#define REG_TEMPO    0x04U
#define REG_VOLUME   0x08U
#define REG_PATTERN  0x0CU

static XIic Iic;

static void AudioWrite(u32 offset, u32 value)
{
    Xil_Out32(AUDIO_BASEADDR + offset, value);
}

static int CodecWrite(u8 reg, u16 data)
{
    u8 buffer[2];
    int bytes_sent;

    buffer[0] = (u8)((reg << 1) | ((data >> 8) & 0x01U));
    buffer[1] = (u8)(data & 0xFFU);

    bytes_sent = XIic_Send(
        Iic.BaseAddress,
        CODEC_I2C_ADDRESS,
        buffer,
        2,
        XIIC_STOP
    );

    usleep(1000);

    return (bytes_sent == 2) ? XST_SUCCESS : XST_FAILURE;
}

static int InitializeCodec(void)
{
    int status;

    status = CodecWrite(15, 0x000);
    if (status != XST_SUCCESS)
        return status;

    usleep(10000);

    status = CodecWrite(6, 0x030);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(0, 0x017);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(1, 0x017);
    if (status != XST_SUCCESS)
        return status;

    /* Maximum left and right headphone output volume */
    status = CodecWrite(2, 0x17F);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(3, 0x17F);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(4, 0x010);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(5, 0x000);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(7, 0x00A);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(8, 0x000);
    if (status != XST_SUCCESS)
        return status;

    usleep(10000);

    status = CodecWrite(9, 0x001);
    if (status != XST_SUCCESS)
        return status;

    status = CodecWrite(6, 0x020);
    if (status != XST_SUCCESS)
        return status;

    return XST_SUCCESS;
}

int main(void)
{
    int status;

    /*
     * One repeating trap groove:
     *
     * Step 0: Kick
     * Step 1: Hi-hat
     * Step 2: Rest
     * Step 3: Hi-hat
     * Step 4: Snare
     * Step 5: Hi-hat
     * Step 6: Kick
     * Step 7: Hi-hat
     *
     * 01 = kick
     * 10 = snare
     * 11 = hi-hat
     * 00 = rest
     */
    const u32 TRAP_PATTERN = 0xDECDU;

    xil_printf("\r\nECE520 trap step sequencer demo\r\n");

    status = XIic_Initialize(&Iic, IIC_DEVICE_ID);
    if (status != XST_SUCCESS) {
        xil_printf("ERROR: AXI IIC initialization failed\r\n");
        return XST_FAILURE;
    }

    status = XIic_Start(&Iic);
    if (status != XST_SUCCESS) {
        xil_printf("ERROR: AXI IIC start failed\r\n");
        return XST_FAILURE;
    }

    status = InitializeCodec();
    if (status != XST_SUCCESS) {
        xil_printf("ERROR: SSM2603 codec initialization failed\r\n");
        xil_printf("Check the IIC pins and codec power\r\n");
        return XST_FAILURE;
    }

    /* Making a groove */
    AudioWrite(REG_TEMPO, 140U);
    AudioWrite(REG_VOLUME, 255U);
    AudioWrite(REG_PATTERN, TRAP_PATTERN);

    /* Start the sequencer */
    AudioWrite(REG_RUN, 1U);

    xil_printf("Codec initialized successfully\r\n");
    xil_printf("Maximum volume enabled\r\n");
    xil_printf("groove running: tempo=140, pattern=0xDECD\r\n");

    while (1) {
        usleep(1000000);
    }

    return XST_SUCCESS;
}
