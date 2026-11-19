# workplace-activity-reminder

## 1. Project Goal

The goal of this project is to help hospital staff who work at computers, such as nurses, radiographers and office staff, take short movement breaks during the working day. Each user chooses movements and times, and at those times a small window on the Windows desktop shows the movement as an animation.

The project shows how Power Apps, SharePoint lists and Power Automate work together with PowerShell, Task Scheduler and Event Viewer on the Windows PC, and how the history of each user is kept private. All data in this project is fictional.

## 2. The Request: A Reminder on the Screen That Follows Each Person

The movement breaks are run by occupational health (Företagshälsan). Karin Lindqvist, a physiotherapist and ergonomist there, asked IT for a reminder on the screen on 10 November 2026. Figure 1 shows the whole app from the side of the people around it: who asked for it, who builds it, who installs it, and who uses it.

![The movement break app: who asks for it, who builds it, who installs it, who uses it](Screenshots/overview-movement-break-app.png)

*Figure 1. The movement break app and the people around it.*

The figure is read from left to right. Karin's request goes to the developer (the yellow row). The numbers in Figure 1 match the order of the work: the developer does the orange steps and hospital IT the blue ones:

1. **Builds the data:** the lists for the movements, each person's settings and each answer, and a library for the animations (GIFs) in SharePoint.
2. **Sets the permissions:** each person may see only their own settings and answers.
3. **Builds the app:** a Power Apps app where staff choose movements and times and see their own week.
4. **Builds the pop-up:** a PowerShell script that shows the animation with the buttons Done and Skip.
5. **Builds the summary:** a Power Automate flow that counts the answers per department every week, without names.
6. **Installs on every PC:** IT installs the app once on each PC, and a task starts it at every sign-in.

The staff then choose their movements and times once, and the reminder appears on any PC they sign in to. Karin sees how much the app is used, and IT can read the app's own log lines when a reminder is missed. How the parts work together is explained in Section 3.

### 2.1 Today: Only a Poster

Many hospital staff work at a PC for a large part of the day. Some are nurses and radiographers, for example Elin Nyström at the emergency department (Akutmottagningen) and Jonas Berg at the radiology department (Röntgenkliniken). They use shared PCs and often work at a different PC from one shift to the next. Others are office staff, for example Sanna Holmgren at HR, who mostly sit at their own PC. Sitting still at a screen for a long time can cause neck and shoulder pain, and short movement breaks help.

Today, the only help is a poster that Karin made. It is saved on the occupational health site "Friskvård" in SharePoint (Figure 2):

1. The title "Ta en rörelsepaus" (take a movement break) and the advice: a few minutes every hour at the computer, choose one or more movements.
2. The eight movements, each with a small picture and one line of instructions, for example "Nackrullning" (neck roll) and "Ögonpaus" (eye break).

![The poster with the eight movements](Screenshots/sharepoint-poster-eight-movements.png)

*Figure 2. The poster "Ta en rörelsepaus" on the Friskvård site.*

The poster is the same for everyone, and nothing reminds a person when it is time for a break. Karin also has no way to see whether anyone does the movements.

### 2.2 What the App Must Do

Karin's request describes what the app must do. Each person chooses their own movements and the times for their breaks. At those times, a small window with the movement as an animation appears on the screen, so nobody has to remember the break by themselves. Because many staff change PC between shifts, the settings must follow the person to any PC they sign in to. Each person's settings and answers are private, so nobody else on the staff can see them. IT installs the app once on every PC, and each person decides whether to use it. Karin wants to see if the app is used, but only as counts per department, without names. And when a reminder does not appear, IT must be able to see why on the PC.

## 3. How the App Works: From the Settings to the Reminder on the Screen

The app has a few parts that work together, as shown in Figure 1. This section follows Elin Nyström through one working day, to show what each part does.

**All data is kept on the SharePoint site "Friskvård".** The site holds the eight movements with their animations, one row with the settings of each person, and one row for each answer. A SharePoint list is like a shared table on a website, with columns and rows. Because the data is kept there and not on a PC, it follows Elin to any PC she uses. This matters on shared PCs, where the Windows user data of a person is often removed after sign-out.

**Elin chooses her breaks in the app.** She opens the app, which is built in Power Apps, a Microsoft tool for building small business apps. She picks the movements she wants and the times for her breaks, and turns the reminder on. The app saves her choices in her own settings row. Nobody else on the staff can see or change that row.

**The reminder starts when Elin signs in to Windows.** Every PC has a small program written in PowerShell, the script language that is built into Windows. Task Scheduler, the Windows program that starts other programs at a set time or event, starts it each time someone signs in. The program signs in to SharePoint as Elin and reads her settings. If she has not turned the reminder on, it stops at once.

**At each chosen time, the movement appears on the screen.** A small window shows the animation of the movement with two buttons, Done and Skip. Elin's answer is saved in SharePoint, and she can see her own week in the app.

**When something goes wrong, IT can see it.** The program writes its own lines in the log of the PC, which is read in Event Viewer. If Elin says "no reminder appeared today", IT can check what happened on that PC.

**Karin sees if the app is used.** Once a week, a flow in Power Automate counts the answers per department and saves the numbers in a list on the Friskvård site. A flow is a set of automatic steps between Microsoft 365 services. The list shows no names.

**IT puts the app on every PC.** An administrator runs one install script on each PC. It copies the program and sets up the start at sign-in, so every person who signs in to that PC can use the app.

All parts meet on the Friskvård site, so the data there is built first.
