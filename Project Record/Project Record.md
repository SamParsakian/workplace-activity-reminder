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

## 4. The Data: Four Places for the App on the Friskvård Site

As explained in Section 3, all parts of the app read and save their data on the SharePoint site "Friskvård". This section shows the four places that hold this data. Figure 3 gives the big picture first: what each place holds, who fills it, and how they are linked.

![The four places for the data on the Friskvård site and how they are linked](Screenshots/sharepoint-data-map.png)

*Figure 3. The data of the app on the Friskvård site.*

- **Movement GIFs** holds the eight animations, one file for each movement. A GIF is a small picture file that can move, like a short film without sound.
- **Movements** is a list with one row for each movement: its name, the part of the body, the instructions and a link to its animation.
- **Settings** is a list with one row for each person: the movements and times that person has chosen, and whether the reminder is on.
- **History** is a list with one row for each answer, Done or Skip, given in the pop-up.

Karin keeps the first two up to date, because she owns the content of the movement breaks. The other two are filled by the staff themselves, from the app and from the pop-up. They are empty at the start.

All four can be found under **Site contents** in the menu of the site (Figure 4):

1. **Site contents** in the left menu shows everything that is stored on the site.
2. The four new places. The column **Items** shows how many rows or files each one holds: 8 animations, 8 movements, and no settings or answers yet.

![Site contents of Friskvård with the four places for the app](Screenshots/sharepoint-site-contents.png)

*Figure 4. The four places for the app under Site contents.*

### 4.1 The Movements and Their Animations

The movements on Karin's poster ([Figure 2](Screenshots/sharepoint-poster-eight-movements.png)) are now stored as data that the app can use.

**The animations are kept in a picture library.** A library in SharePoint stores files, the same way as a folder. A picture library is a library made for images: it shows each file as a small picture. The library "Movement GIFs" holds the eight GIF files (Figure 5):

1. **Movement GIFs** in the left menu.
2. The view **Thumbnails**, which shows a small picture of each file.
3. The eight animations. Each file name is the movement name without Swedish letters, for example `nackrullning.gif` for "Nackrullning".

![The picture library Movement GIFs with the eight animations](Screenshots/sharepoint-movement-gifs-library.png)

*Figure 5. The eight animations in the picture library "Movement GIFs".*

**The movements are kept in a list.** The list "Movements" has one row for each movement, in the same order as on the poster (Figure 6):

1. **Movements** in the left menu.
2. **Title** is the name of the movement, and **BodyArea** is the part of the body it helps, for example Nacke (neck) or Rygg (back). BodyArea is a choice column: the value is picked from a fixed list, so the same body part is always written the same way. This makes it possible to filter the movements by body part in the app.
3. **Instructions** is the same short text as on the poster.
4. **GIF** is a link to the animation in the picture library. A click on it opens the animation.

![The list Movements with the eight movements](Screenshots/sharepoint-movements-list.png)

*Figure 6. The eight movements in the list "Movements".*

**How to see the columns of a list.** Every list has a settings page that shows its columns and their types. It is opened from the list itself (Figure 7):

1. Open the list, here **Movements**.
2. Click the **gear icon** at the top right.
3. Click **List settings**.

![How to open the settings page of a list](Screenshots/sharepoint-open-list-settings.png)

*Figure 7. Opening List settings from the list "Movements".*

The settings page of "Movements" shows the columns of the list (Figure 8):

1. The page title shows which list the settings belong to.
2. The four columns and their types. A tick under **Required** means that a row cannot be saved without a value. Only GIF may be empty, for example while Karin is still making a new animation. The columns below them, such as Created and Modified By, are added by SharePoint to every list automatically.

![The columns of the list Movements](Screenshots/sharepoint-movements-list-settings.png)

*Figure 8. The columns of the list "Movements".*

### 4.2 The Settings: One Row for Each Person

The list "Settings" holds the choices of each person. When Elin saves her choices in the app, the app creates her row here, and later changes the same row. The list is empty until the first person uses the app.

The settings page shows the columns (Figure 9):

1. The name of the list, **Settings**.
2. The five columns:
   - **UserEmail** (text, required) is the e-mail address of the person the row belongs to, for example Elin's. The app uses it to find "my own row".
   - **Movements** (lookup) holds the movements the person has chosen. A lookup column takes its values from another list, here from the list "Movements". The person can choose more than one. Because it points to the list, a new movement that Karin adds can be chosen at once.
   - **Times** (choice) holds the times of the breaks. The choices go from 00:00 to 23:30 in steps of 30 minutes, so the night shift can also choose times. More than one time can be chosen.
   - **Days** (choice) holds the weekdays when the reminder is used, Mån (Monday) to Sön (Sunday).
   - **Active** (Yes/No) says whether the reminder is on. It is No at the start, so nobody gets a reminder before they have chosen to use the app.

![The columns of the list Settings](Screenshots/sharepoint-settings-list-settings.png)

*Figure 9. The columns of the list "Settings".*

### 4.3 The History: One Row for Each Answer

The list "History" holds the answers. Each time a reminder appears and the person clicks Done or Skip, the pop-up adds one row. The app shows these rows in "My week", and the weekly summary counts them.

The settings page shows the columns (Figure 10):

1. The page title, **History**.
2. The five columns:
   - **Movement** (text, required) is the name of the movement that was shown.
   - **ReminderTime** (date and time) is the time the reminder was planned for, for example 14:00.
   - **Answer** (choice, required) is Klar (done) or Hoppade över (skipped).
   - **AnsweredAt** (date and time) is when the person clicked. Together with ReminderTime, it shows if the answer came at once or much later.
   - **Computer** (text) is the name of the PC where the reminder appeared. This helps IT when a reminder is missed on one PC.

   The automatic column **Created By** shows who the answer belongs to, so the list needs no extra column for the person.

![The columns of the list History](Screenshots/sharepoint-history-list-settings.png)

*Figure 10. The columns of the list "History".*

The Friskvård site now holds everything the app needs: the eight movements with their animations, and two lists that are ready for the settings and answers of each person. Who may see which rows is not set yet. This becomes important as soon as the staff start to use the app.

## 5. Privacy: Each Person Sees Only Their Own Rows

As said at the end of Section 4, it is not yet set who may see which rows. The settings and answers belong to each person: Elin's chosen times, or how often she skipped a break, are not something Jonas should see. This section shows how the Friskvård site is set so that the staff can use the app, but each person sees only their own rows.

**Why the site itself must be protected.** The app uses each person's own sign-in when it reads and saves data. This means that whatever Elin may do in the app, she may also do directly on the site. Hiding something in the app is therefore not enough. The protection must be on the site and on the lists.

Figure 11 gives the big picture: the staff group, the site owners, and what each of them may do in the four places from Section 4.

![Who can see and change what on the Friskvård site](Screenshots/sharepoint-privacy-map.png)

*Figure 11. Who can see and change what on the Friskvård site.*

- **The staff** are collected in one group, "Rörelsepaus - användare" (Swedish for "Movement break - users"). IT creates the group.
- **Movements and Movement GIFs** can be read by the group, but not changed. Only Karin changes the movements.
- **Settings and History** can be filled by the group, but each person sees and changes only the rows they created.
- **Karin and IT** own the site. Site owners always see and change everything, also all rows in Settings and History. That is why only the people responsible for the app are owners. The weekly summary that Karin reads shows no names.

### 5.1 One Group for All Staff Who Use the App

Permissions are given to a group, not to each person. When a new nurse starts to use the app, IT only adds her to the group, and she gets the right permissions everywhere at once. Nobody has to change the site.

The group is a security group in Microsoft Entra, the place where the hospital's accounts and groups are managed. A security group is only used to give permissions. It has no mailbox and no team chat.

The group and its members are seen in the Microsoft Entra admin center (Figure 12):

1. **Groups** in the left menu, where the group is opened from the list of all groups.
2. The name of the group, **Rörelsepaus - användare**, and the page **Members**.
3. **Members** in the menu of the group.
4. The three members: Elin Nyström, Jonas Berg and Sanna Holmgren.

![The members of the group Rörelsepaus - användare in Microsoft Entra](Screenshots/entra-group-members.png)

*Figure 12. The three members of the staff group in Microsoft Entra.*

### 5.2 Read Access to the Site and the Movements

The staff must be able to open the site, so that the app can read the movements and show the animations. A SharePoint site comes with three groups of its own:

- **Friskvård Owners** have Full Control: they can change everything, also the permissions.
- **Friskvård Members** have Edit: they can add and change content and lists.
- **Friskvård Visitors** have Read: they can open and read everything, but change nothing.

Read is exactly what the staff need on the site, so the staff group is put into Friskvård Visitors. Karin, as the site owner, sees this on the permissions page of the site, which is opened with the **gear icon** > **Site permissions** > **Advanced permissions settings** (Figure 13):

1. The tab **PERMISSIONS** of the page.
2. **Friskvård Visitors** with the permission level **Read**.
3. A note from SharePoint that some content on the site has different permissions. These are the lists Settings and History, explained in Section 5.3.

![The permissions of the Friskvård site](Screenshots/sharepoint-site-permissions.png)

*Figure 13. The three groups of the site and their permission levels.*

A click on **Friskvård Visitors** shows who is in it (Figure 14):

1. **Friskvård Visitors**, the group that may read the site.
2. The staff group **Rörelsepaus - användare** as its only member.

![The staff group inside Friskvård Visitors](Screenshots/sharepoint-site-visitors-group.png)

*Figure 14. The staff group is a member of Friskvård Visitors.*

The list Movements and the library Movement GIFs have no permissions of their own. They inherit the permissions of the site, which means they use the same permissions as the site. So the staff can read the movements and the animations, but only Karin can change them.

### 5.3 Own Rows in Settings and History

Settings and History need two things that the rest of the site does not have:

- **The staff must be able to add rows.** Read is not enough, because the app saves the settings and the pop-up saves the answers.
- **Each person may only see their own rows.**

**Where these settings are.** Both are set on the settings page of the list, which is opened from the list with the **gear icon** > **List settings**, the same way as in [Figure 7](Screenshots/sharepoint-open-list-settings.png) (Figure 15):

1. The list **Settings** in the left menu.
2. **Advanced settings**, where it is set which rows a person can see.
3. **Permissions for this list**, where it is set who may use the list.

![The settings page of the list Settings with the two links](Screenshots/sharepoint-settings-list-settings-links.png)

*Figure 15. The two links on the settings page of the list "Settings".*

**Who may use the list.** The list Settings does not inherit the permissions of the site. It has unique permissions: its own list of who may do what. The three site groups are kept as they are, and the staff group gets the level **Contribute**. Contribute means that a person can add, change and delete rows, but cannot change the list itself, such as its columns or its settings (Figure 16):

1. **Delete unique permissions**. This button would make the list inherit the permissions of the site again. It is shown because the list has its own.
2. The note **This list has unique permissions**.
3. The staff group with **Contribute**. "Domain Group" means that the group comes from Microsoft Entra, not from the site.

![The permissions of the list Settings](Screenshots/sharepoint-settings-list-permissions.png)

*Figure 16. The list "Settings" has its own permissions, with Contribute for the staff group.*

**Which rows each person may see.** Contribute alone would let Elin see Jonas's row. The item-level permissions on the page **Advanced settings** stop this. An item is one row of the list (Figure 17):

1. The page **Advanced Settings** of the list Settings.
2. The part **Item-level Permissions**.
3. **Read access**: "Read items that were created by the user". A person sees only the rows they created.
4. **Create and Edit access**: "Create items and edit items that were created by the user". A person can add new rows, but can change only their own.

![The item-level permissions of the list Settings](Screenshots/sharepoint-settings-item-level.png)

*Figure 17. Item-level permissions: each person reads and edits only their own rows.*

The note on the left of Figure 17 says that some people can still read and edit all rows. These are the people who manage the site, such as Karin and IT, as shown in [Figure 11](Screenshots/sharepoint-privacy-map.png).

The list History has exactly the same settings: unique permissions with Contribute for the staff group, and the same two item-level choices. Both lists are still empty.

The Friskvård site is now ready for the staff. Elin, Jonas and Sanna can read the movements, and each of them can save their own settings and answers, which nobody else in the group can see. This becomes visible as soon as Elin saves her first settings in the app.
