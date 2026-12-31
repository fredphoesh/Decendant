# Phone widget

Turn your Decent DE1 on or off from your Android phone's Home screen, and see whether it is on.

![The widget: on, off and offline](images/widget.png)

*Green line: on. Red X: off. Grey: the phone cannot reach the tablet.*

## What you need

- An Android phone (Android 9 or later). There is no iPhone version.
- **Decendant** build 3717 or later on the tablet that runs your DE1. Check under **Settings > About**.
- A free [Tailscale](https://tailscale.com) account. It gives your tablet a private web address. You
  do not install Tailscale on the phone.

## Part 1: on the tablet (once)

If the text beside the **Phone Page** code already says "Scan, then install it as an app", skip to Part 2.

1. In Decendant, open **Settings > Connections**.
2. In the Network box, turn on **Enable Network**, then **Remote Web Access**.
3. Under **Sign in to Tailscale**, tap the link. Sign in, or create a free account, then tap **Connect**.
4. Back in Decendant, tap **Set up Tailscale Funnel** if that button is showing. It opens two pages on
   Tailscale's website:
   - **DNS settings:** scroll to the bottom and turn on **HTTPS Certificates**.
   - **Access controls:** tap **JSON editor**, open the **Funnel** panel on the right, tap
     **Add Funnel to policy**, then **Save**.
5. Return to Decendant and wait until the line starting "Tailscale:" says **Active**. The first time can
   take 10 minutes or more.

## Part 2: on the phone

1. Download **[Decendant Widget](https://github.com/fredphoesh/Decenza-Lab/raw/downloads/Decendant-Widget.apk)**
   and open the file. If Android asks, allow your browser to install apps.
2. Open **Decendant Widget** and tap **Scan the code**. Allow the camera.
3. On the tablet, go to **Settings > Connections** and point the phone at the **Phone Page** code.
4. If you use an authenticator code on the tablet, type it in when asked.
5. Tap **Add the widget**, then confirm.

Tap the widget to turn the machine on or off. The picture changes a few seconds later.

## Good to know

- Decendant must be running on the tablet, and the tablet and phone both need the internet.
- Android lets a widget check only about every 15 minutes. If you switch the machine at the tablet, the
  widget can be that far behind, sometimes longer.
- **Keep the code private.** Anyone who has it can control your machine. If it gets out, make a new link
  under **Remote Web Access** on the tablet, then scan again.

## If something is wrong

| What you see | What to do |
|---|---|
| "That was the Tailscale sign-in code" | Finish Part 1, then scan the code beside **Phone Page** |
| **Offline** | Check that Decendant is open on the tablet and "Tailscale:" says **Active**, then tap the widget |
| **No machine** | The tablet is reachable but is not connected to the DE1 |
| **Scan again** | The link was replaced. Open Decendant Widget and scan the new code |

## Using another app on the tablet

The widget does not work with Decent's own DE1 app. It talks to the app on the tablet, not to the machine,
and Decent's app does not have the link it needs.

The widget uses the same Remote Web Access link as official Decenza 2.2.3, so it should work there too,
but this has not been tested. Decenza has no Phone Page code: scan the **Remote Web Access** code, which
appears once Tailscale is active.
