;ZippiEFI
;Disk and image handling
;Copyright (C) 2027 David Badiei

;enumerateDrives (Enumerate and find specific drive for efi app)
;IN: RAX = drive enum number
;OUT: RCX = drive handle, -1 default value
enumerateDrives:
push rax
push rbx
push rdx
push r8
mov qword [enum],rax
;Find all fs handles to parse
mov rcx,2 ;byprotocol search
mov rdx,EFI_SIMPLE_FILE_SYSTEM_PROTOCOL_GUID
mov r8,0
lea r9,[handleCount]
mov rax,qword [efiSystemTable]
mov rax,[rax+EFI_SYSTEM_TABLE.BootServices]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
lea r10,[handlePtr]
mov qword [rsp+32],r10
call qword [rax+EFI_BOOT_SERVICES_TABLE.LocateHandleBuffer]
mov rsp,rbp
pop rbp
;Parse through all found handles
mov rax,0
mov rcx,qword [handlePtr]
loopFindHandles:
push rcx
push rax
;Find volume handle for drive
mov rcx,[rcx]
mov rdx,EFI_SIMPLE_FILE_SYSTEM_PROTOCOL_GUID
lea r8,[efiVolumeHandle]
mov r9,qword [efiSystemTable]
mov r9,[r9+EFI_SYSTEM_TABLE.BootServices]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
mov qword [rsp+32],0
call qword [r9+EFI_BOOT_SERVICES_TABLE.HandleProtocol]
mov rsp,rbp
pop rbp
;Load volume
mov rcx,[efiVolumeHandle]
lea rdx,[efiRootFSHandle]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
mov qword [rsp+32],0
call qword [rcx+EFI_SIMPLE_FILE_SYSTEM_PROTOCOL.OpenVolume]
mov rsp,rbp
pop rbp
;Go to next drive
pop rax
pop rcx
cmp rax,qword [enum]
je doneEnumerateDrives
add rcx,8
inc rax
cmp rax, qword [handleCount]
jnz loopFindHandles
mov rcx,-1
jmp exitEnumerateDrives
doneEnumerateDrives:
mov rcx,[rcx]
exitEnumerateDrives:
pop r8
pop rdx
pop rbx
pop rax
ret

;fileDevicePath
;IN: RCX = drive handle, RSI = file path
;OUT: RAX = file device path
fileDevicePath:
push rbx
push rcx
push rdx
push rsi
push r8
;Get drive path
mov rdx,EFI_DEVICE_PATH_PROTOCOL_GUID
lea r8,[efiDevicePathHandle]
mov r9,qword [efiSystemTable]
mov r9,[r9+EFI_SYSTEM_TABLE.BootServices]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
mov qword [rsp+32],0
call qword [r9+EFI_BOOT_SERVICES_TABLE.HandleProtocol]
mov rsp,rbp
pop rbp
;Get device path size
mov rax,[efiDevicePathHandle]
mov rcx,0
loopGetDevPathSize:
cmp word [rax],0xFF7F
je doneloopGetDevPathSize
movzx edx,word [rax+2]
cmp edx,4
jb doneloopGetDevPathSize
add rcx,rdx
add rax,rdx
jmp loopGetDevPathSize
doneloopGetDevPathSize:
mov [efiDrivePathSize],rcx
;Calculate file path node length
xor rbx,rbx
strSize:
lodsw
add rbx,2
cmp ax,0
jne strSize
add rbx,4
;Calculate total allocation size
mov rdx,[efiDrivePathSize]
add rdx,rbx
add rdx,4
mov rcx,4
lea r8,[efiImgFileBufferHandle]
mov r9,qword [efiSystemTable]
mov r9,[r9+EFI_SYSTEM_TABLE.BootServices]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
mov qword [rsp+32],0
call qword [r9+EFI_BOOT_SERVICES_TABLE.AllocatePool]
mov rsp,rbp
pop rbp
;Copy drive path to new path
mov rsi,[efiDevicePathHandle]
mov rdi,[efiImgFileBufferHandle]
mov rcx,[efiDrivePathSize]
cld
rep movsb
;Append file path
mov byte [rdi],0x04
mov byte [rdi+1],0x04
mov word [rdi+2],bx
add rdi,4
mov rsi,[rsp+8]
loopCopyFilePathNode:
lodsw
stosw
cmp ax,0
jne loopCopyFilePathNode
;Append End Node
mov byte [rdi],0x7F
mov byte [rdi+1],0xFF
mov word [rdi+2],4
pop r8
pop rsi
pop rdx
pop rcx
pop rbx
mov rax,qword [efiImgFileBufferHandle]
ret

;fileDevicePath
;IN: RSI = file path, RCX = drive handle
loadRunImage:
cmp rcx,-1
je skipLoadImage
push rax
push rbx
push rcx
push rdx
push r8
;Get device path
call fileDevicePath
;Load new efi image
mov rcx,0
mov rdx,qword [efiImageHandle]
mov r8,qword [efiImgFileBufferHandle]
mov r9,0
mov r10,qword [efiSystemTable]
mov r10,[r10+EFI_SYSTEM_TABLE.BootServices]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
mov qword [rsp+32],0
lea rax,[efiNewImgHandle]
mov qword [rsp+40],rax
call qword [r10+EFI_BOOT_SERVICES_TABLE.ImageLoad]
mov rsp,rbp
pop rbp
;Start new efi app
mov rcx,qword [efiNewImgHandle]
mov rdx,0
mov r8,0
mov r10,qword [efiSystemTable]
mov r10,[r10+EFI_SYSTEM_TABLE.BootServices]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
mov qword [rsp+32],0
call qword [r10+EFI_BOOT_SERVICES_TABLE.ImageStart]
mov rsp,rbp
pop rbp
pop r8
pop rdx
pop rcx
pop rbx
pop rax
skipLoadImage:
ret