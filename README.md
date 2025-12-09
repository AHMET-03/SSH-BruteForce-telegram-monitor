 HEAD
# SSH-BruteForce-telegram-monitor
=======
# SSH Brute-Force Alert Monitor (Bash + Telegram)

This is a small blue-team project I built to detect SSH brute-force attempts on my Kali Linux machine and get instant alerts on Telegram. It shows that I can work with Linux logs, Bash scripting, and basic incident detection.


## 1. Project idea

When someone tries to guess SSH passwords over and over, the server logs many Failed password messages.  
This project:

- Collects all those failed SSH login attempts into one custom log file.
- Counts how many times each IP address fails.
- Sends me a Telegram message if any IP goes over a limit (for example 3 failed logins).

This is similar to what a junior SOC analyst might do: watch authentication logs and raise an alert for suspicious behaviour.


## 2. How it works (in simple words)

1. SSH logs  
   The SSH service writes messages like “Failed password for invalid user …” into the systemd journal.

2. Custom log file  
   I use journalctl with grep to stream only Failed password lines into /var/log/auth-custom.log.

3. Monitor script (`monitor.sh`)  
   The Bash script:
   - Reads /var/log/auth-custom.log.
   - Uses awk to pull out the source IP of each failed login.
   - Counts how many times each IP appears.
   - If the count is higher than a threshold, it sends a message to my Telegram bot using curl and the Telegram Bot API. [web:70][web:71]

4. Alert  
   I receive a Telegram message that includes:
   - Attacker IP address.
   - Number of failed attempts.
   - Time of the alert.

---

## 3. Files in this project

- monitor.sh – Bash script that checks the custom log, counts failed attempts per IP and sends Telegram alerts.
- README.md – This explanation and usage guide.

---

## 4. How to run it yourself

### Step 1 – Enable SSH on Kali.

sudo apt update
sudo apt install openssh-server -y
sudo systemctl enable -now ssh

Make sure SSH is running:

sudo systemctl status ssh

You should see it “active (running)”.

### Step 2 – Create a Telegram bot

1. Open Telegram and start a chat with @BotFather.
2. Use /newbot and follow the steps to create a bot.
3. Copy the bot token BotFather gives you.
4. Start a chat with your new bot and send any message (for example `hi`).
5. In a browser, open  
   https://api.telegram.org/bot<YOUR_TOKEN>/getUpdates  
   and look for "chat":{"id": 123456789, ...} – this number is your CHAT_ID.

### Step 3 – Configure the script

Open monitor.sh and set your own values:


TOKEN="YOUR-BOT-TOKEN-HERE"
CHAT_ID="YOUR-CHAT-ID-HERE"

Leave the rest of the script as it is.

### Step 4 – Start collecting failed SSH logins

In one terminal on Kali, run:



sudo journalctl -fu ssh.service -0 short | grep - line-buffered "Failed password" | sudo tee -a / var/log/auth-custom.log


This command keeps running and appends every Failed password line to /var/log/auth-custom.log.

### Step 5 – Start the alert monitor

In a second terminal on Kali, in the project folder:

chmod +x monitor.sh
sudo ./monitor.sh


You should see:


Starting SSH Brute Force Monitor

### Step 6 – Simulate an attack from another machine

On another laptop on the same network:

1. Find the Kali IP from ip a (for example 192.168.15.128 or `172.20.10.2`).
2. On the second laptop, open a terminal or PowerShell and run:


ssh fakuser@<kali_IP>

3. When it asks for a password, type anything wrong several times until you see “Permission denied”.
4. Repeat the command a couple of times to create multiple failures from the same IP.

After a short delay:

- The custom log will show the new Failed password lines.
- The script will print lines such as  
  [ALERT SENT] 172.20.10.4 (3 attempts)
- You will get a Telegram message from your bot with the attacking IP and number of attempts. [web:70]

---

## 5. Skills this project shows

- Comfortable using Linux and the terminal.
- Reading and filtering logs with journalctl, grep, awk, and pipes.
- Writing Bash scripts with loops, conditions, and basic log parsing.
- Integrating with an external API (Telegram Bot API) using curl.
- Simulating and detecting a simple brute-force attack from another host on the network. [web:62][web:63][web:71]

You can mention this as a “SSH Brute-Force Alert Monitor” project on your resume and link to this repository to show hands-on SOC / blue-team skills.
 1da3833 (Initial commit: SSH Brute-force alert monitor)
