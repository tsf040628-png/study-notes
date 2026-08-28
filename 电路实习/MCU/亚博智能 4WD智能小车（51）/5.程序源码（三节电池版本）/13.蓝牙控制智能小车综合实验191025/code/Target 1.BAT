SET C51INC=C:\Keil\C51\INC\Atmel\;C:\Keil\C51\INC\
SET C51LIB=C:\Keil\C51\LIB
SET CPU_TYPE=AT89S52
SET CPU_VENDOR=Atmel
SET UV2_TARGET=Target 1
SET CPU_XTAL=0x01F78A40
"C:\Keil\C51\BIN\C51.EXE" @main.__i
"C:\Keil\C51\BIN\C51.EXE" @bsp.__i
"C:\Keil\C51\BIN\C51.EXE" @uart.__i
"C:\Keil\C51\BIN\C51.EXE" @motor.__i
"C:\Keil\C51\BIN\C51.EXE" @timer.__i
"C:\Keil\C51\BIN\C51.EXE" @colorled.__i
"C:\Keil\C51\BIN\C51.EXE" @csb.__i
"C:\Keil\C51\BIN\C51.EXE" @SENSOR~1.__I
"C:\Keil\C51\BIN\C51.EXE" @mode.__i
"C:\Keil\C51\BIN\BL51.EXE" @BLUETO~1.LNP
"C:\Keil\C51\BIN\OH51.EXE" "bluetooth" 
