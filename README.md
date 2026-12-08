# sof-ssx-8336-fix

## Disclaimer – I am not a developer, engineer, or anything of the sort; I’m just an ordinary user :)

This repo created for fix problem with sof-essx8336 audio

I'm use this for my laptop (Chuwi Corebook XPro) **ZCoBXplY2H220700811**

sound-es-8336-fix.tar - configs (ucm2) , (wireplubmer) 
fix-audio.sh - script

This audio chip (ES 8336) is quite finicky on Linux. I struggled with it for a long time, but I managed to fix it using Claude and my own knowledge.
This was my 3rd or 4th attempt :)

I’ve shared this repository in the hope that it might help others resolve this issue, should they encounter it.
I do NOT guarantee a fix, but it might be of help to you. I used it on Arch GNU/Linux.
But if you have problems with audio - you can try

mini-tutorial:
- tar -xf sound-es-8336-fix.tar
- Move configs (ucm2, wireplumber) to ~/.config (mv ucm2 wureplumber ~/.config)
- Use "chmod +x fix-audio.sh" and "./fix-audio.sh"
- reboot
- Done
