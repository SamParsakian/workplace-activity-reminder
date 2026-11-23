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
4. **Builds the pop-up:** a PowerShell script that shows the animation with the buttons Done, Skip and Later.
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

**At each chosen time, the movement appears on the screen.** A small window shows the animation of the movement with two buttons, Done and Skip, and a choice to be reminded again later. Elin's answer is saved in SharePoint, and she can see her own week in the app.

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
2. **Title** is the name of the movement, and **BodyArea** is the part of the body it helps, for example Nacke (neck) or Rygg (back). BodyArea is a choice column: the value is picked from a fixed list, so the same body part is always written the same way. The app shows it under the name of each movement.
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

## 6. The Settings Screen: Elin Chooses Her Movements and Times

As said at the end of Section 5, the privacy becomes visible when Elin saves her first settings. This section shows the screen where she does that. It is the first screen of the app, built in Power Apps by the developer of the app in IT. On this screen, each person picks their movements, the times and the days for their breaks, and turns the reminder on or off.

### 6.1 A New App Connected to the Friskvård Lists

The app is a canvas app. In a canvas app, the developer places every part of the screen by hand, like on a blank page. It is created in Power Apps under **Create** (Figure 18):

1. **Create** in the left menu.
2. **Create from blank**, which starts an empty canvas app. The app is named `workplace-activity-reminder` and uses the tablet format, which fits a PC screen.

![Creating a blank canvas app in Power Apps](Screenshots/powerapps-create-from-blank.png)

*Figure 18. A new canvas app is started from blank.*

**The app gets its data from SharePoint.** With **Add data** > **SharePoint**, the app is pointed to the Friskvård site, and the lists it needs are picked (Figure 19):

1. **Movements**, to show the eight movements, and **Settings**, to read and save each person's choices.
2. **Connect** adds both lists to the app.

![Choosing the lists Movements and Settings for the app](Screenshots/powerapps-choose-lists.png)

*Figure 19. The app uses the lists Movements and Settings.*

The two lists now show in the **Data** pane (Figure 20):

1. The **Data** icon in the left bar.
2. The two lists, each with a SharePoint connection. A connection is the app's way into a service such as SharePoint.

![The Data pane with the two lists](Screenshots/powerapps-data-two-lists.png)

*Figure 20. The two lists in the Data pane of the app.*

The connection always signs in as the person who uses the app, not as the developer. When Elin uses the app, SharePoint sees Elin. This is why the permissions from Section 5 apply in the app too.

### 6.2 Controls, Properties and Formulas

The screen is built from controls. A control is one part of the screen, such as a text, a list or a button. Each control has properties, such as its size, its text or what it shows. The value of a property is a formula, written in Power Fx, the formula language of Power Apps. It works much like a formula in Excel.

The settings screen has these controls:

- **lblMovements**, **lblTimes**, **lblDays** and **lblActive** are labels: the headings "Välj dina rörelser", "Tider", "Dagar" and "Påminnelser".
- **galMovements** is a gallery. A gallery shows the same layout once for each row of a list, here once for each movement: the animation, the name and the body part.
- **chkChoose** is a check box inside the gallery, so every movement gets its own box "Välj" (choose).
- **cmbTimes** and **cmbDays** are combo boxes: drop-down lists where more than one value can be picked.
- **tglActive** is a toggle, an on/off switch for the reminder.
- **btnSave** is the button "Spara" (save).

**Where a formula is set.** All formulas are set the same way. The combo box for the times shows it (Figure 21):

1. The control is selected in the **Tree view**, the list of all controls on the screen.
2. The property is picked in the drop-down at the top left, here **Items**, which says what the control lists.
3. The formula is written in the formula bar next to it. `Choices(Settings.Times)` takes the choices of the column Times in the list Settings, so the combo box offers exactly the times from 00:00 to 23:30.
4. The control on the screen, with two times picked.

![Where a property and its formula are set](Screenshots/powerapps-property-example.png)

*Figure 21. The property Items of the combo box cmbTimes and its formula.*

### 6.3 What Each Control Does

Figure 22 shows the finished screen with the formulas that make it work. The numbers match the list below.

![The settings screen with the formulas of each control](Screenshots/powerapps-settings-screen-formulas.png)

*Figure 22. The settings screen and the formulas behind it.*

1. **Load the saved choices (SettingsScreen, OnVisible).** OnVisible runs each time the screen opens. It looks up the row in Settings where UserEmail is the e-mail of the person who uses the app (`User().Email`), and keeps it in a variable called `varMyRow`. A variable is a named place where the app keeps a value while it runs. Then it puts the saved movements into a collection called `colChosen`. A collection is a small table that lives only inside the app. If the person has no row yet, both stay empty.
2. **Choose a movement (chkChoose).** The box is ticked when the movement is in `colChosen` (Default). Ticking it adds the movement to `colChosen` (OnCheck), and removing the tick takes it out again (OnUncheck). So `colChosen` always holds what is ticked on the screen.
3. **Choose the times (cmbTimes).** The combo box lists all times from the column Times (Items) and starts with the times saved in the person's row (DefaultSelectedItems).
4. **Choose the days (cmbDays).** The same for the days, from Mån to Sön.
5. **Save (btnSave, OnSelect).** OnSelect runs when the button is clicked. First it checks the choices (see Section 6.4). Then it saves them with `Patch`, the function that writes a row to a list. If the person has no row yet, Patch creates a new one (`Defaults(Settings)`). If the row exists, Patch changes it. Last, a green message "Dina inställningar är sparade." (your settings are saved) is shown. If the save fails, for example when the network is down, the app shows "Det gick inte att spara. Försök igen." (it could not be saved, try again) instead (`IfError`).

All properties that were set on the screen, as text:

| Control | Property | Formula |
|---|---|---|
| SettingsScreen | OnVisible | `Set(varMyRow, LookUp(Settings, UserEmail = User().Email)); ClearCollect(colChosen, ForAll(varMyRow.Movements As saved, LookUp(Movements, ID = saved.Id)))` |
| galMovements | Items | `Movements` |
| Image1 (in the gallery) | Image | `ThisItem.GIF` |
| Title1 (in the gallery) | Text | `ThisItem.Title` |
| Subtitle1 (in the gallery) | Text | `ThisItem.BodyArea.Value` |
| chkChoose | Text | `"Välj"` |
| chkChoose | Default | `ThisItem.ID in colChosen.ID` |
| chkChoose | OnCheck | `Collect(colChosen, ThisItem)` |
| chkChoose | OnUncheck | `RemoveIf(colChosen, ID = ThisItem.ID)` |
| cmbTimes | Items | `Choices(Settings.Times)` |
| cmbTimes | DefaultSelectedItems | `varMyRow.Times` |
| cmbTimes | InputTextPlaceholder | `"Välj tider"` |
| cmbDays | Items | `Choices(Settings.Days)` |
| cmbDays | DefaultSelectedItems | `varMyRow.Days` |
| cmbDays | InputTextPlaceholder | `"Välj dagar"` |
| tglActive | Default | `If(IsBlank(varMyRow), true, varMyRow.Active)` |
| tglActive | TrueText / FalseText | `"På"` / `"Av"` |
| btnSave | Text | `"Spara"` |
| btnSave | OnSelect | the formula in box 5 of Figure 22 |

The toggle starts as on for a new person, because a person who opens the app usually wants the reminder. If a row exists, it shows the saved value.

**Why the saved movements are loaded one by one.** A simpler formula would ask "is this movement in the saved list?" for every movement. Power Apps cannot send that kind of question to SharePoint, so it would only check the first rows of the list and warn about it. Looking up each saved movement by its ID is a question SharePoint can answer directly, however long the list becomes.

### 6.4 A Check Before Saving

A row without movements, times or days would give a reminder that never appears. So the button checks the choices before it saves. If one is missing, the app shows a red message and saves nothing:

- "Välj minst en rörelse." (choose at least one movement)
- "Välj minst en tid." (choose at least one time)
- "Välj minst en dag." (choose at least one day)

Here all times are removed, and Spara is clicked (Figure 23):

1. The red message "Välj minst en tid.".
2. Tider is empty. The movements and days are still chosen, so only this one check stops the save.

![The app stops the save when no time is chosen](Screenshots/powerapps-check-before-save.png)

*Figure 23. No time is chosen, so the app does not save.*

### 6.5 Sharing the App with the Staff

The app is saved and then published with **Publish**, which makes the new version the one that users get. Then the developer shares it with the staff group from Section 5.1. Sharing is done from the app list on the Power Apps home page, with the **three dots** next to the app > **Share** (Figure 24):

1. A note that the app uses data that may need more permissions. The staff already have these permissions on the Friskvård site (Section 5), so nothing more is needed.
2. The staff group **Rörelsepaus - användare**. The group gets the role User: its members can use the app, but not change it.
3. **Share** gives the group access.

![Sharing the app with the staff group](Screenshots/powerapps-share-app-group.png)

*Figure 24. The app is shared with the staff group.*

Like on the site, the app is shared with the group and not with each person. A new nurse who joins the group can use the app at once.

### 6.6 Elin and Jonas Use the App

Elin opens Power Apps at `apps.powerapps.com`. The app shows under **Shared with me**. The first time she opens it, Power Apps asks her to allow the connection (Figure 25):

1. The SharePoint connection, signed in as **Elin**, not as the developer.
2. What the app may do: read and write records (rows).
3. **Allow** creates Elin's own connection.

![Elin allows the app to use SharePoint as her](Screenshots/powerapps-allow-connection-elin.png)

*Figure 25. Elin allows the app's connection to SharePoint.*

Elin has never saved anything, so the screen opens empty (Figure 26):

1. No movement is ticked.
2. Tider and Dagar are empty. Rows of other people in Settings, such as the one the developer saved while building the app, are not shown, because Elin did not create them.

![The settings screen opens empty for Elin](Screenshots/powerapps-first-open-elin.png)

*Figure 26. The first time Elin opens the app, nothing is chosen.*

Elin ticks two movements, picks her times and days, and clicks Spara (Figure 27):

1. The green message "Dina inställningar är sparade.".
2. Her movements: Nackrullning and Axellyft.
3. Her times, 15:00 and 16:00, on Tor (Thursday) and Fre (Friday), with the reminder on.

![Elin's choices are saved](Screenshots/powerapps-saved-elin.png)

*Figure 27. Elin's own settings are saved.*

**Jonas cannot see Elin's choices.** Jonas Berg opens the same app on his own account and saves his own choices, which are different. Nothing of Elin's row shows on his screen (Figure 28):

1. His movements: Armsträckning and Handledscirklar. The list is scrolled down to show the last movements, Ryggsträckning and Ögonpaus.
2. His times, 07:00, 08:00 and 09:00, on Mån, Tis and Ons.

![Jonas sees and saves only his own choices](Screenshots/powerapps-own-row-jonas.png)

*Figure 28. Jonas has his own row and sees nothing of Elin's.*

The list Settings now holds one row for Elin and one for Jonas. Each of them sees only their own row in the app, exactly as set in Section 5.3.

The settings screen is finished. Each person can choose their movements, times and days, save them with a check that nothing is missing, and find them again the next time they open the app. The app is shared with the staff group, and Elin and Jonas have shown that each person sees only their own settings.

## 7. The Pop-up: The Movement Appears on the Screen

Section 6 showed where Elin chooses her movements and times. This section shows what she sees when it is time for a break: a small window on her screen with the movement. The window is made by a PowerShell script on the PC.

PowerShell is the script language that is built into Windows. A script is a text file with commands that Windows runs from top to bottom. The pop-up is the script [`App/Show-ActivityReminder.ps1`](../App/Show-ActivityReminder.ps1). It uses Windows Forms, the part of Windows that draws windows, texts and buttons, so nothing extra has to be installed on the PC.

**What the script gets.** The script does not know which movement to show. It gets three values, called parameters, from whoever starts it:

- **Movement**, the name of the movement, for example `Nackrullning`.
- **Instructions**, the short text from the list Movements.
- **GifPath**, where the animation is stored on the PC.

**What the script does.** It builds the window in four parts, from top to bottom: the title, the animation, the name with the instructions, and the answer buttons. Then it shows the window and waits until the person clicks a button.

**Two choices made for a hospital.** A reminder window must never stand in the way of patient care. If Elin is in the middle of an emergency, she must be able to put the reminder aside. So the window opens in front of other programs, but it does not stay in front: Elin can click on another program and work there first. And besides Klar and Hoppa över, there is a third choice, **Senare** (later), which brings the reminder back after 10 minutes.

### 7.1 The Script, Part by Part

The whole script is shown below in seven parts, in the same order as in the file. Lines that start with `#` are comments: notes for people, which Windows skips. Each part is followed by the lines that matter most.

The script has seven parts:

| Part | What it does |
|---|---|
| 1. Description and parameters | Tells people what the script is for, and names the three values it needs |
| 2. Windows Forms | Loads the part of Windows that draws windows |
| 3. The window | Makes the window: title, size, no X, opens in front |
| 4. The animation | Puts the GIF in the window |
| 5. The name and the instructions | Writes the two texts under the GIF |
| 6. The answer buttons | Makes Klar, Hoppa över and Senare, each with its own result |
| 7. Show and answer | Shows the window, waits, and gives back the answer |

**Part 1: Description and parameters.** The text between `<#` and `#>` is a description for people who read the script. The `param` block names the three values the script needs. `Mandatory` means the script does not start without them.

```powershell
<#
.SYNOPSIS
    Shows one movement break reminder: the animation, the instructions and the answer buttons.

.DESCRIPTION
    A small window appears in front of all other windows. It shows the movement as an
    animated GIF, its name and its instructions. The person clicks "Klar" (done),
    "Hoppa över" (skip) or "Senare" (later). The script returns the answer, so the
    script that started it can save it in SharePoint, or show the reminder again later.

    The window cannot be closed with the X button. The person must choose one answer,
    so every reminder gets exactly one answer.

.EXAMPLE
    .\Show-ActivityReminder.ps1 -Movement "Nackrullning" `
        -Instructions "Rulla huvudet lugnt från sida till sida, 5 gånger." `
        -GifPath "C:\Program Files\ActivityReminder\gifs\nackrullning.gif"
#>
param(
    # The name of the movement, for example "Nackrullning".
    [Parameter(Mandatory)] [string] $Movement,

    # The short instruction text from the list Movements.
    [Parameter(Mandatory)] [string] $Instructions,

    # The full path to the GIF file on the PC.
    [Parameter(Mandatory)] [string] $GifPath
)
```

- `$Movement`, `$Instructions` and `$GifPath`: a word that starts with `$` is a variable, a named box that holds a value. The rest of the script uses these three boxes.

**Part 2: Windows Forms.** These two lines load Windows Forms and its drawing tools. The blue color is the same as the buttons in the app, so the pop-up looks like it belongs to the app.

```powershell
# Windows Forms is the part of Windows that draws windows, texts and buttons.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Colors and font of the app, so the pop-up looks like the Power App.
$blue  = [System.Drawing.Color]::FromArgb(56, 96, 178)
$font  = 'Segoe UI'
```

- `FromArgb(56, 96, 178)`: a color made of red, green and blue, each from 0 to 255.

**Part 3: The window.** An empty window is made, and then its settings are filled in one by one, like the properties of a control in Power Apps (Section 6).

```powershell
# --- The window ---------------------------------------------------------------
$form = New-Object System.Windows.Forms.Form
$form.Text            = 'Dags för en rörelsepaus'      # "Time for a movement break"
$form.ClientSize      = New-Object System.Drawing.Size(420, 530)
$form.StartPosition   = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.ControlBox      = $false      # no X, minimize or maximize: the person must answer
$form.TopMost         = $true       # opens in front of other windows (turned off below)
$form.ShowInTaskbar   = $true
$form.BackColor       = [System.Drawing.Color]::White
```

- `ControlBox = $false`: removes the X and the buttons to make the window small or big. The person answers with one of the buttons instead.
- `TopMost = $true`: the window opens in front of every other program. This is turned off again in Part 6, as soon as the window is shown.
- `FixedDialog`: the window cannot be made bigger or smaller with the mouse.
- `Size(420, 530)`: 420 pixels wide and 530 pixels high.

**Part 4: The animation.** A PictureBox is a box that shows a picture. When the picture is a GIF, it plays the animation by itself.

```powershell
# --- The animation ------------------------------------------------------------
# A PictureBox plays an animated GIF by itself.
$picture = New-Object System.Windows.Forms.PictureBox
$picture.Location = New-Object System.Drawing.Point(90, 20)
$picture.Size     = New-Object System.Drawing.Size(240, 240)
$picture.SizeMode = 'Zoom'
if (Test-Path -LiteralPath $GifPath) {
    $picture.Image = [System.Drawing.Image]::FromFile($GifPath)
}
$form.Controls.Add($picture)
```

- `Point(90, 20)`: the place of the box, 90 pixels from the left and 20 from the top of the window. The same idea is used for every part below.
- `if (Test-Path ...)`: the GIF is loaded only if the file exists. If it is missing, the window still appears with the name and the instructions, so the reminder is never lost.
- `Controls.Add`: puts the box into the window.

**Part 5: The name and the instructions.** A Label is a piece of text in a window. The first label is the name in big bold letters, the second is the instructions.

```powershell
# --- The name and the instructions --------------------------------------------
$title = New-Object System.Windows.Forms.Label
$title.Text      = $Movement
$title.Font      = New-Object System.Drawing.Font($font, 16, [System.Drawing.FontStyle]::Bold)
$title.Location  = New-Object System.Drawing.Point(20, 272)
$title.Size      = New-Object System.Drawing.Size(380, 36)
$title.TextAlign = 'MiddleCenter'
$form.Controls.Add($title)

$text = New-Object System.Windows.Forms.Label
$text.Text      = $Instructions
$text.Font      = New-Object System.Drawing.Font($font, 11)
$text.Location  = New-Object System.Drawing.Point(30, 312)
$text.Size      = New-Object System.Drawing.Size(360, 60)
$text.TextAlign = 'TopCenter'
$form.Controls.Add($text)
```

- `Text = $Movement` and `Text = $Instructions`: the two labels show the values the script was given in Part 1.

**Part 6: The answer buttons.** Each button gets a DialogResult: the result the window gives when that button is clicked. Klar gives `OK`, Hoppa över gives `Ignore` and Senare gives `Retry`. Clicking any of them closes the window. At the end of this part, the window is told what to do when it is shown.

```powershell
# --- The answer buttons -------------------------------------------------------
# Each button closes the window with its own result: OK = done, Ignore = skip,
# Retry = later.
$done = New-Object System.Windows.Forms.Button
$done.Text         = 'Klar'
$done.Font         = New-Object System.Drawing.Font($font, 12, [System.Drawing.FontStyle]::Bold)
$done.Location     = New-Object System.Drawing.Point(40, 395)
$done.Size         = New-Object System.Drawing.Size(160, 48)
$done.BackColor    = $blue
$done.ForeColor    = [System.Drawing.Color]::White
$done.FlatStyle    = 'Flat'
$done.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.Controls.Add($done)

$skip = New-Object System.Windows.Forms.Button
$skip.Text         = 'Hoppa över'
$skip.Font         = New-Object System.Drawing.Font($font, 12)
$skip.Location     = New-Object System.Drawing.Point(220, 395)
$skip.Size         = New-Object System.Drawing.Size(160, 48)
$skip.FlatStyle    = 'Flat'
$skip.DialogResult = [System.Windows.Forms.DialogResult]::Ignore
$form.Controls.Add($skip)

$later = New-Object System.Windows.Forms.Button
$later.Text         = 'Senare (om 10 minuter)'
$later.Font         = New-Object System.Drawing.Font($font, 10)
$later.Location     = New-Object System.Drawing.Point(40, 458)
$later.Size         = New-Object System.Drawing.Size(340, 40)
$later.FlatStyle    = 'Flat'
$later.FlatAppearance.BorderSize = 0
$later.ForeColor    = $blue
$later.DialogResult = [System.Windows.Forms.DialogResult]::Retry
$form.Controls.Add($later)

$form.AcceptButton = $done          # Enter means "Klar"

# The window opens in front, but does not stay in front. If something urgent happens,
# for example in the emergency department, the person can work in another program first.
$form.Add_Shown({
    $form.Activate()
    $form.TopMost = $false
})
```

- `DialogResult = ...OK`, `...Ignore` and `...Retry`: the link between a button and the answer.
- `FlatAppearance.BorderSize = 0`: Senare has no frame, so it looks like a small link under the two main buttons.
- `AcceptButton = $done`: pressing Enter is the same as clicking Klar.
- `Add_Shown({ ... })`: runs once, right when the window appears. It moves the window to the front (`Activate`) and then turns `TopMost` off, so the window does not stay in front of everything.

**Part 7: Show and answer.** `ShowDialog()` shows the window and waits until it closes. Then the time is noted, the window is cleaned away from memory, and the result is turned into an answer. The answer is given back as one small record with three fields.

```powershell
# --- Show the window and wait for the answer ----------------------------------
$result = $form.ShowDialog()
$answeredAt = Get-Date

if ($picture.Image) { $picture.Image.Dispose() }
$form.Dispose()

# Turn the result into an answer. Klar and Hoppade över are the same words as the
# choice column Answer in History. Senare is not saved: the reminder comes back later.
if ($result -eq [System.Windows.Forms.DialogResult]::OK) {
    $answer = 'Klar'
}
elseif ($result -eq [System.Windows.Forms.DialogResult]::Retry) {
    $answer = 'Senare'
}
else {
    $answer = 'Hoppade över'
}

[pscustomobject]@{
    Movement   = $Movement
    Answer     = $answer
    AnsweredAt = $answeredAt
}
```

- `$result = $form.ShowDialog()`: the script stops here while the window is open, and `$result` gets the result of the clicked button.
- `Get-Date`: the date and time of the answer.
- `if`, `elseif` and `else`: OK becomes Klar, Retry becomes Senare, and everything else becomes Hoppade över. If the window is closed in any other way, for example with Alt+F4 on the keyboard, it also counts as Hoppade över.
- `[pscustomobject]@{ ... }`: the record with Movement, Answer and AnsweredAt. This is what the script gives back.

### 7.2 Trying the Pop-up: Klar, Hoppa över and Senare

To try it, Windows PowerShell is opened in the project folder, and the script is started by hand with the movement Nackrullning:

```powershell
.\App\Show-ActivityReminder.ps1 -Movement "Nackrullning" -Instructions "Rulla huvudet lugnt från sida till sida, 5 gånger." -GifPath "$PWD\Assets\movement-gifs\nackrullning.gif"
```

`$PWD` means the folder PowerShell is in right now, so the GIF is found in the folder `Assets\movement-gifs` of the project.

The window appears in the middle of the screen, in front of the PowerShell window (Figure 29):

1. The command that starts the script, with the three values.
2. The title "Dags för en rörelsepaus" (time for a movement break). There is no X to close the window, and no button to make it small.
3. The animation, the same GIF as in the app. A GIF plays by itself in the window.
4. The name of the movement and its instructions.
5. The two main buttons: **Klar** (done) and **Hoppa över** (skip). Enter on the keyboard means Klar.
6. **Senare (om 10 minuter)**: later, in 10 minutes.

![The command and the pop-up with the movement Nackrullning](Screenshots/powershell-popup-nackrullning.png)

*Figure 29. The command starts the script, and the pop-up shows the movement and waits for an answer.*

**What the script gives back.** When a button is clicked, the window closes and the script returns the answer. Because the script was started by hand, the answer is printed in the same PowerShell window, right under the command that started it. This is the record from Part 7 of the script ([Section 7.1](#71-the-script-part-by-part)), with its three fields as columns. Klar and Hoppade över are the same words as the choice column Answer in the list History (Section 4.3), so these answers can be saved there without any change. Senare is not saved: it only means that the reminder comes back later.

The same command was started three times, and a different button was clicked each time (Figure 30):

1. The first pop-up: **Klar**, with the date and time of the click.
2. The second pop-up: **Hoppade över**.
3. The third pop-up: **Senare**.

![The three answers Klar, Hoppade över and Senare](Screenshots/powershell-results-three-answers.png)

*Figure 30. Each button gives its own answer, printed under the command.*

The pop-up works on its own: it shows any movement it is given and returns Elin's answer. It does not yet know Elin's settings, and the answer is only printed in the PowerShell window, not saved anywhere. Its place is the list History in SharePoint. For that, the script must be able to sign in to SharePoint as Elin.
