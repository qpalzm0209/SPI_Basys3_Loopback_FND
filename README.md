# SPI Basys3 Loopback FND

## 프로젝트 개요

Basys3 FPGA에서 SPI Master와 SPI Slave를 구성하고, 전송된 데이터를 loopback으로 확인한 뒤 FND에 표시하는 SPI 통신 프로젝트입니다.

## 목표 동작

- SPI Master가 입력 데이터를 SPI frame으로 변환해 전송합니다.
- SPI Slave가 MOSI/SCLK/CS 신호를 수신해 데이터를 복원합니다.
- 수신 데이터는 FND 표시용 packet으로 변환됩니다.
- 7-segment scanner가 4자리 FND를 동적 구동합니다.

## 기술 스택

| 구분 | 내용 |
| --- | --- |
| 핵심 개념 | SPI, Master/Slave, loopback, clock domain crossing, FND dynamic scan |
| 사용 장비 | Basys3 FPGA, 4-digit 7-segment FND |
| 사용 언어 | SystemVerilog |
| 개발 도구 | Vivado, HDL simulation testbench |

## 시스템 구조

```text
basys3_spi_loopback_top
├─ spi_hex_master_core
│  ├─ hex_packet_formatter
│  └─ spi_master
├─ spi_fnd_slave_core
│  ├─ spi_mode0_slave_rx
│  ├─ hex_packet_decoder
│  └─ hex_digit_registers
├─ sevenseg_scanner
│  └─ hex_to_7seg
└─ toggle_bus_sync
```

- `basys3_spi_loopback_top`: Basys3 보드 입출력, SPI 송수신, FND 표시부를 연결하는 탑 모듈입니다.
- `spi_hex_master_core`: 전송할 hex 데이터를 SPI packet으로 만들고 Master 전송을 담당합니다.
- `spi_master`: SCLK, CS, MOSI를 생성하는 SPI Master 핵심 모듈입니다.
- `spi_mode0_slave_rx`: SPI mode 0 기준으로 Slave 수신을 수행합니다.
- `spi_fnd_slave_core`: 수신 packet을 해석해 FND에 표시할 digit 값으로 저장합니다.
- `sevenseg_scanner`: 여러 자리 FND를 빠르게 순환 구동합니다.
- `toggle_bus_sync`: SPI 수신 완료 신호를 안정적으로 시스템 clock 영역에 전달합니다.

## 검증 방식

- `spi_fnd_link_tb`, `spi_master_tb`, `tb_spi_master`를 통해 SPI 전송 및 loopback 동작을 확인할 수 있습니다.
