;ZippiEFI
;Disk and image handling include
;Copyright (C) 2027 David Badiei

handleCount dq 0
handlePtr dq 0
enum dq 0
efiDrivePathSize dq 0
efiNewImgHandle dq 0
EFI_DEVICE_PATH_PROTOCOL_GUID: dd 0x09576e91, 0x11d26d3f, 0xa000398e, 0x3b726972