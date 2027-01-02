;ZippiEFI
;Disk and image handling include
;Copyright (C) 2027 David Badiei

handleCount dq 0
handlePtr dq 0
enum dq 0
efiDrivePathSize dq 0
efiNewImgHandle dq 0
EFI_DEVICE_PATH_PROTOCOL_GUID dd 0x09576E91, 0x11D26D3F, 0xA000398E, 0x3B7269C9
