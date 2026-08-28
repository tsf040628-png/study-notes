SHELL := cmd.exe
CYGWIN=nontsec
export PATH := C:\Windows\system32;C:\Windows;C:\Windows\System32\Wbem;C:\Windows\System32\WindowsPowerShell\v1.0\;C:\Program Files\dotnet\;C:\Program Files\NVIDIA Corporation\NVIDIA NvDLISR;D:\runtime\win64;D:\bin;C:\Program Files (x86)\NVIDIA Corporation\PhysX\Common;D:\Desktop\shixi\WinNT\Bin\;C:\Program Files\IVI Foundation\VISA\Win64\Bin\;D:\Desktop\shixi\WinNT\Bin;C:\WINDOWS\system32;C:\WINDOWS;C:\WINDOWS\System32\Wbem;C:\WINDOWS\System32\WindowsPowerShell\v1.0\;C:\Users\DELL\AppData\Local\Microsoft\WindowsApps;C:\Program Files (x86)\Common Files\Hilscher GmbH\TLRDecode;C:\Users\DELL\AppData\Local\Microsoft\WindowsApps;C:\Program Files (x86)\Common Files\Hilscher GmbH\TLRDecode;D:\Desktop\shixi\AS412\bin-en\4.12;D:\Desktop\shixi\AS412\bin-en\4.11;D:\Desktop\shixi\AS412\bin-en\4.10;D:\Desktop\shixi\AS412\bin-en\4.9;D:\Desktop\shixi\AS412\bin-en\4.8;D:\Desktop\shixi\AS412\bin-en\4.7;D:\Desktop\shixi\AS412\bin-en\4.6;D:\Desktop\shixi\AS412\bin-en\4.5;D:\Desktop\shixi\AS412\bin-en\4.4;D:\Desktop\shixi\AS412\bin-en\4.3;D:\Desktop\shixi\AS412\bin-en\4.2;D:\Desktop\shixi\AS412\bin-en\4.1;D:\Desktop\shixi\AS412\bin-en\4.0;D:\Desktop\shixi\AS412\bin-en
export AS_BUILD_MODE := BuildAndTransfer
export AS_VERSION := 4.12.6.106
export AS_WORKINGVERSION := 4.12
export AS_COMPANY_NAME :=  
export AS_USER_NAME := DELL
export AS_PATH := D:/Desktop/shixi/AS412
export AS_BIN_PATH := D:/Desktop/shixi/AS412/bin-en
export AS_PROJECT_PATH := D:/Desktop/shixi/XXXXXXX
export AS_PROJECT_NAME := test1013
export AS_SYSTEM_PATH := D:/Desktop/shixi/AS/System
export AS_VC_PATH := D:/Desktop/shixi/AS412/AS/VC
export AS_TEMP_PATH := D:/Desktop/shixi/XXXXXXX/Temp
export AS_CONFIGURATION := Config1
export AS_BINARIES_PATH := D:/Desktop/shixi/XXXXXXX/Binaries
export AS_GNU_INST_PATH := D:/Desktop/shixi/AS412/AS/GnuInst/V4.1.2
export AS_GNU_BIN_PATH := D:/Desktop/shixi/AS412/AS/GnuInst/V4.1.2/4.9/bin
export AS_GNU_INST_PATH_SUB_MAKE := D:/Desktop/shixi/AS412/AS/GnuInst/V4.1.2
export AS_GNU_BIN_PATH_SUB_MAKE := D:/Desktop/shixi/AS412/AS/GnuInst/V4.1.2/4.9/bin
export AS_INSTALL_PATH := D:/Desktop/shixi/AS412
export WIN32_AS_PATH := "D:\Desktop\shixi\AS412"
export WIN32_AS_BIN_PATH := "D:\Desktop\shixi\AS412\bin-en"
export WIN32_AS_PROJECT_PATH := "D:\Desktop\shixi\XXXXXXX"
export WIN32_AS_SYSTEM_PATH := "D:\Desktop\shixi\AS\System"
export WIN32_AS_VC_PATH := "D:\Desktop\shixi\AS412\AS\VC"
export WIN32_AS_TEMP_PATH := "D:\Desktop\shixi\XXXXXXX\Temp"
export WIN32_AS_BINARIES_PATH := "D:\Desktop\shixi\XXXXXXX\Binaries"
export WIN32_AS_GNU_INST_PATH := "D:\Desktop\shixi\AS412\AS\GnuInst\V4.1.2"
export WIN32_AS_GNU_BIN_PATH := "D:\Desktop\shixi\AS412\AS\GnuInst\V4.1.2\bin"
export WIN32_AS_INSTALL_PATH := "D:\Desktop\shixi\AS412"

.suffixes:

ProjectMakeFile:

	@'$(AS_BIN_PATH)/4.9/BR.AS.AnalyseProject.exe' '$(AS_PROJECT_PATH)/test1013.apj' -t '$(AS_TEMP_PATH)' -c '$(AS_CONFIGURATION)' -o '$(AS_BINARIES_PATH)'   -sfas -buildMode 'BuildAndTransfer'   

