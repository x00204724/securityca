@echo off
REM scripts/vbox-setup.bat - Create Ubuntu VM for Security CA (Run as Admin) - Auto-downloads ISO if missing

set PROJECT_DIR=%CD%
set ISO_PATH=%PROJECT_DIR%\ubuntu-24.04.iso
set VM_NAME=security-ca-vm

REM Auto-download Ubuntu ISO if missing
if not exist "%ISO_PATH%" (
  echo Downloading Ubuntu 24.04 Server ISO...
  powershell -Command "Invoke-WebRequest -Uri 'https://releases.ubuntu.com/24.04/ubuntu-24.04-live-server-amd64.iso' -OutFile '%ISO_PATH%'"
  echo ISO downloaded to %ISO_PATH%
) else (
  echo ISO found at %ISO_PATH%
)

echo Step 1.1-1.3: Create VM...
VBoxManage createvm --name "%VM_NAME%" --ostype Ubuntu_64 --register

VBoxManage modifyvm "%VM_NAME%" --cpus 2 --memory 4096 --vram 16 --firmware efi
VBoxManage createhd --filename "%PROJECT_DIR%/%VM_NAME%.vdi" --size 30720 --format VDI
VBoxManage storagectl "%VM_NAME%" --name SATA --add sata --controller IntelAHCI
VBoxManage storageattach "%VM_NAME%" --storagectl SATA --port 0 --device 0 --type hdd --medium "%PROJECT_DIR%/%VM_NAME%.vdi"
VBoxManage storageattach "%VM_NAME%" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "%ISO_PATH%"

echo Step 1.4: Network setup...
VBoxManage modifyvm "%VM_NAME%" --nic1 nat --nic2 hostonly --hostonlyadapter VBoxNet0

echo VM '%VM_NAME%' created! Run: VBoxManage startvm "%VM_NAME%" --type headless
echo After install, run scripts/vm-prereqs.sh inside VM.
pause

