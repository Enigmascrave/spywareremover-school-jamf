#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "Please run this script as root"
  exit 1
fi

echo "Checking for Jamf MDM profiles..."
if profiles list | grep -qi "jamf"; then
  echo "WARNING: A Jamf MDM profile was detected on this system."
  echo "Please remove it by going to System Settings > Privacy & Security > Profiles,"
  echo "or by running 'sudo profiles remove -all' (may require disabling SIP)."
  echo "Proceeding with file removal..."
  sleep 3
fi

echo "Removing hidden admin user 'hkisagent'..."
sysadminctl -deleteUser hkisagent 2>/dev/null
dscl . -delete /Users/hkisagent 2>/dev/null
rm -rf /Users/hkisagent
rm -rf /var/hkisagent

echo "Unloading Jamf services..."
launchctl unload /Library/LaunchDaemons/com.jamfsoftware.* 2>/dev/null

echo "Terminating Jamf processes..."
killall -9 JamfDaemon JamfProCommService 2>/dev/null

echo "Removing file locks..."
chflags -R nouchg "/Library/Application Support/JAMF" 2>/dev/null
chflags -R nouchg /usr/local/bin/jamf 2>/dev/null
chflags -R nouchg /Library/Preferences/com.jamfsoftware.jamf.plist 2>/dev/null
chflags -R nouchg /Library/LaunchDaemons/com.jamfsoftware.task.1.plist 2>/dev/null

echo "Deleting Jamf files and directories..."
rm -rf /usr/local/bin/jamf
rm -rf /usr/local/jamf
rm -rf "/Library/Application Support/JAMF"

rm -f /Library/LaunchDaemons/com.jamfsoftware.*
rm -f /Library/LaunchAgents/com.jamfsoftware.*
rm -f /Library/Preferences/com.jamfsoftware.*

rm -rf /private/var/root/Library/HTTPStorages/com.jamf*
rm -rf /private/var/root/Library/Caches/SentryCrash/jamf*
rm -rf /private/var/root/Library/Caches/SentryCrash/JamfDaemon
rm -rf /private/var/root/Library/Caches/com.jamf*
rm -rf /private/var/db/receipts/com.jamfsoftware.*
rm -rf /private/var/log/jamf.log
rm -rf /private/var/run/jamf

rm -rf /private/var/folders/*/*/*/JAMF
rm -rf /private/var/folders/*/*/*/C/com.jamfsoftware.selfservice.mac

rm -rf ~/Library/Application\ Support/com.jamfsoftware.selfservice.mac
rm -rf ~/Library/Preferences/com.jamfsoftware.selfservice.mac.plist
rm -rf ~/Library/HTTPStorages/com.jamfsoftware.selfservice.mac
rm -rf ~/Library/Logs/JAMF

rm -rf /System/Volumes/Data/usr/local/jamf
rm -rf "/System/Volumes/Data/Library/Application Support/JAMF"
rm -rf /System/Volumes/Data/private/var/root/Library/Caches/SentryCrash/jamf
rm -rf /System/Volumes/Data/private/var/folders/*/*/*/JAMF

echo "Removal complete."