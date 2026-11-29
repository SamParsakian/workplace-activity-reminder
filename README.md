# Workplace Activity Reminder

A movement-break reminder for hospital staff who work at computers. Each person chooses movements and times in a Power Apps app, and at those times a small window on the Windows desktop shows the movement as an animation. Occupational health sees how much the app is used per department, without names.

All data in this project is fictional.

## What It Does

- **Choose breaks:** a Power Apps app where each person picks movements, times and days, and sees their own week.
- **Get reminded:** a PowerShell pop-up shows the movement with the buttons Klar (done), Hoppa över (skip) and Senare (later). Task Scheduler starts it at every sign-in, on any PC the person uses.
- **Keep it private:** all data is on one SharePoint site. Each person sees only their own settings and answers.
- **Never lose an answer:** without network, answers wait on the PC and are sent later.
- **Help IT:** every step of the reminder is written to the Windows log and can be read in Event Viewer.
- **Install in one step:** one script sets up a PC for every person who signs in to it.
- **Report the use:** a Power Automate flow counts the answers per department every Monday, with its own service account.

## The Big Picture

![The movement break app: who asks for it, who builds it, who installs it, who uses it](Project%20Record/Screenshots/overview-movement-break-app.png)

Who may see which answers, and how the weekly summary leaves the names behind:

![Who sees which answers in History, and what reaches Weekly Summary](Project%20Record/Screenshots/sharepoint-who-sees-which-answers.png)

## Project Record

The full story is in the **[Project Record](Project%20Record/Project%20Record.md)**: the request, the data and the permissions, the app, the pop-up script part by part, the sign-in, Task Scheduler, Event Viewer, a real incident and its fix, the install script and the weekly summary, each with annotated screenshots. This README only gives the overview.

## Repository Structure

```
App/
  Start-ActivityReminder.ps1              signs in, reads the settings, shows the reminders, saves the answers
  Show-ActivityReminder.ps1               the pop-up window with the animation
  Install-ActivityReminder.ps1            installs, updates or removes the reminder on a PC (run as admin)
  ActivityReminder.config.example.json    template for the settings file of the hospital
Assets/movement-gifs/                     the eight movement animations
Project Record/                           the Project Record and its screenshots
```

## Requirements

- Microsoft 365 with SharePoint Online, Power Apps and Power Automate.
- A SharePoint site with the lists Movements, Settings, History and Weekly Summary and the library Movement GIFs (Project Record, Section 4).
- An app registration in Microsoft Entra with the delegated permissions User.Read and Sites.Selected, limited to that site (Section 8).
- Windows 11 with Windows PowerShell 5.1 and the module Microsoft.Graph.Authentication (the install script adds it), and admin rights on each PC for the install.
- A licensed service account for the weekly summary flow (Section 14).

## How to Run

1. **Set up SharePoint:** the site, the lists and the permissions as in Sections 4 and 5.
2. **Build the app:** the Settings screen and the My week screen as in Sections 6 and 9, and share it with the staff group.
3. **Make the settings file:** copy `App/ActivityReminder.config.example.json` to `App/ActivityReminder.config.json` and fill in the tenant ID, the application ID and the site address. This file is not in the repository.
4. **Install on each PC:** open PowerShell with **Run as administrator** and run:

   ```powershell
   .\App\Install-ActivityReminder.ps1              # install, or update to this version
   .\App\Install-ActivityReminder.ps1 -Uninstall   # remove the reminder from the PC
   ```

5. **Build the weekly summary flow:** as the service account, as in Section 14.

**Development and production.** In development, the reminder is started by hand in a normal PowerShell window (`.\App\Start-ActivityReminder.ps1`), so each run can be followed on the screen, and the flow is started with **Run** in Power Automate. In production, Task Scheduler starts the reminder at every sign-in without a window, and the flow runs by itself every Monday at 06:00, Swedish time.

## Results

- Each person sees only their own settings and answers. The only account besides the site owners that reads all answers is the service account of the weekly summary, and it can only read.
- An answer given without network waited on the PC and was saved in SharePoint first thing at the next run, when the network was back.
- When a list was renamed and answers stopped arriving, the warning in Event Viewer pointed straight to the cause.
- One install script replaced four manual steps per PC, and made the reminder work for every person who signs in.
- The weekly summary of week 48 counted 59 answers from six people in three departments, with exactly the same numbers as History, and no names.

## Technologies

Power Apps, SharePoint Online, Power Automate, Microsoft Entra, PowerShell 5.1 (Microsoft Graph), Task Scheduler, Event Viewer.
