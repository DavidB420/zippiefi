;ZippiEFI
;Disk and image handling
;Copyright (C) 2027 David Badiei

;enumerateDrives (Enumerate and find specific drive for efi app)
;IN: RAX = drive enum number
enumerateDrives:
push rax
push rbx
push rcx
push rdx
push r8
mov qword [enum],rax
;Find all fs handles to parse
mov rcx,2 ;byprotocol search
mov rdx,EFI_LOADED_IMAGE_PROTOCOL_GUID
mov r8,0
lea r9,[HandleCount]
mov rax,qword [efiSystemTable]
mov rax,[rax+EFI_SYSTEM_TABLE.BootServices]
push rbp
mov rbp,rsp
and rsp,-16
sub rsp,48
mov qword [rsp+32],HandlePtr
call qword [rax+EFI_BOOT_SERVICES_TABLE.LocateHandleBuffer]
mov rsp,rbp
pop rbp
;Parse through all found handles
mov rax,0
mov rcx,qword [HandlePtr]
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
cmp rax, qword [HandleCount]
jnz loopFindHandles
doneEnumerateDrives:
pop r8
pop rdx
pop rcx
pop rbx
pop rax
ret