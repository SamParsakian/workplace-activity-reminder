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

## 8. Signing In: Elin's Answers Are Saved in SharePoint

Section 7 ended with a pop-up that shows a movement and returns Elin's answer, but saves it nowhere. This section connects the pop-up to SharePoint. A second script signs in as Elin, reads her own row in the list Settings, shows her movements at her chosen times, and saves each answer as a new row in the list History.

**How can a script on the PC sign in as Elin?** A script cannot open SharePoint by itself. It needs an app registration: an entry in Microsoft Entra that describes a program and what that program may do. It works like a visitor badge at the hospital entrance: the badge says who may use it and which doors it opens. The script shows this badge when it signs in, and Elin signs in with her own account. No password is stored in the script or on the PC.

**Why Elin's own account, and not one account for everyone?** Section 5.3 set each list so that a person sees only the rows they created. This works only if every answer is saved by the person who gave it. With one shared account for all staff, every row would belong to that account, and the privacy from Section 5 would be lost. So the script always works as the person who uses the PC, and can never do more than that person may do.

The table shows everything that must be set before the script can work, who sets it, and where it is shown:

| What | Who sets it | What it allows | Shown in |
|---|---|---|---|
| App registration "Rörelsepaus" | IT, once | A program on the hospital PCs may sign in with the staff's own accounts | Section 8.1 |
| Permission User.Read | IT, once | The script may read the name of the person who signed in | Section 8.1 |
| Permission Sites.Selected, with the site Friskvård | IT, once | The script may open only the sites IT names, and IT names only Friskvård | Section 8.1 |
| Assignment to the staff group | IT, once | Only members of "Rörelsepaus - användare" may use the app registration | Section 8.2 |
| Permissions on the site and the lists | Karin and IT | What each person may see and change on Friskvård | Section 5 |
| The settings file on the PC | IT, at install | Tells the script which hospital, app registration and site to use | Section 8.3 |

### 8.1 The App Registration: A Badge That Opens Only One Door

**Where:** Microsoft Entra admin center > App registrations > Rörelsepaus.

**What is set:** IT registers the app once for the whole hospital. The registration is called "Rörelsepaus", the same name the staff see in the app. Three settings make it safe for a hospital (Figure 31):

1. **App registrations** in the left menu, where every program of the hospital is registered.
2. The app registration **Rörelsepaus**. Its IDs are hidden in the figure. The script needs two of them, and they are kept in the settings file (Section 8.3).
3. **Supported account types: My organization only.** Only accounts of the hospital can sign in, never accounts from outside.
4. **Client credentials: Add a certificate or secret.** The link means that the registration has no certificate and no secret (a password for programs). There is nothing that could be copied from a PC and used somewhere else.
5. **Redirect URIs: 2 public client.** A public client is a program that runs on the person's own PC and signs in with the person's own account. The two addresses are where Windows sends the result of the sign-in back to the script.

![The app registration Rörelsepaus in Microsoft Entra](Screenshots/entra-app-registration-rorelsepaus.png)

*Figure 31. The app registration "Rörelsepaus": hospital accounts only, no secret, and a public client.*

**What the badge opens.** A permission says what a program may do in Microsoft 365. A delegated permission is used on behalf of the signed-in person: the program may do only what the permission allows AND what the person may do. The page **API permissions** shows the two permissions of Rörelsepaus (Figure 32):

1. **API permissions** in the menu of the app registration.
2. The two permissions: **Sites.Selected** and **User.Read**.
3. **Delegated** for both, so the script always works as the person.
4. **Granted for Stockholm Demo Hospital.** IT has approved the permissions once for all staff (admin consent), so nobody is asked to approve them at the first sign-in.

![The two delegated permissions of Rörelsepaus](Screenshots/entra-app-api-permissions.png)

*Figure 32. The permissions Sites.Selected and User.Read, both delegated and approved by IT.*

In plain words: **User.Read** lets the script read who signed in, for example `elin.nystrom@...`, so it can find her row in Settings. **Sites.Selected** opens no site at all by itself. IT then names the sites the app may use, one by one, and for Rörelsepaus IT has named only Friskvård, with the right to write rows. The script can therefore never open any other SharePoint site of the hospital, such as an HR site, even if the person who uses it has access there. This naming is done once by IT with Microsoft Graph and has no page of its own in the admin center.

### 8.2 Only the Staff Group May Use the Badge

**Where:** Microsoft Entra admin center > Enterprise applications > Rörelsepaus.

**What is set:** Every app registration also has a second page, the enterprise application. It decides who in the hospital may use it. Without a setting there, every account of the hospital could sign in to Rörelsepaus. For a reminder that only some staff use, that is more than needed (Figure 33):

1. The enterprise application **Rörelsepaus**. It is opened from the app registration with the link "Managed application in local directory" in [Figure 31](Screenshots/entra-app-registration-rorelsepaus.png).
2. **Properties** in the menu.
3. **Assignment required? Yes.** Only people who are assigned to the app may sign in to it. Everybody else is stopped by Microsoft Entra before the script reaches SharePoint.

![The properties of the enterprise application Rörelsepaus](Screenshots/entra-enterprise-app-properties.png)

*Figure 33. Assignment required: only assigned people may use Rörelsepaus.*

The people are assigned through the same group as in Section 5.1, so that IT manages the staff in one place (Figure 34):

1. The page **Users and groups** of the enterprise application.
2. **Users and groups** in the menu.
3. The group **Rörelsepaus - användare** as the only assignment. Its members are Elin, Jonas and Sanna, as shown in [Figure 12](Screenshots/entra-group-members.png).

![The staff group is assigned to Rörelsepaus](Screenshots/entra-enterprise-app-users-groups.png)

*Figure 34. The staff group is the only assignment of Rörelsepaus.*

When a new nurse starts to use the app, IT adds her to the group once. She then gets the right permissions on the site (Section 5) and may use the sign-in of the script at the same time.

### 8.3 The Settings File: Where the Script Finds the Hospital

The script must know three things about the hospital: the ID of the hospital's Microsoft Entra (the tenant), the ID of the app registration, and the address of the Friskvård site. These are not secrets, but they belong to one hospital and should not be written inside the script. So they are kept in a small settings file next to the script, `ActivityReminder.config.json`.

The project holds an example of this file with empty places, [`App/ActivityReminder.config.example.json`](../App/ActivityReminder.config.example.json). IT fills in the real values once and copies the file to the PCs together with the script:

```json
{
    "TenantId": "<the tenant ID of the hospital>",
    "ClientId": "<the application ID of the app registration Rörelsepaus>",
    "SiteUrl": "https://<hospital>.sharepoint.com/sites/friskvard"
}
```

JSON is a simple text format for settings: each name in quotes is followed by its value.

### 8.4 The Script, Part by Part

The second script is [`App/Start-ActivityReminder.ps1`](../App/Start-ActivityReminder.ps1). It runs once per sign-in to Windows and stays open during the day. For each reminder, it starts the pop-up from Section 7 and waits for the answer.

One question shapes the whole script: **what happens if the network is gone when Elin clicks Klar?** On a hospital PC, the network can drop for a moment, for example when a laptop on a cart moves between two wireless access points. An answer must never be lost because of that. So each answer is first written to a small file on the PC, in a folder called the queue, and only then sent to SharePoint. A file that is sent is removed. A file that cannot be sent stays and is sent again before the next reminder. This is like putting a letter in the outbox: if the post office is closed, the letter waits there and goes with the next post.

The script uses Microsoft Graph, the common way to reach Microsoft 365 services such as SharePoint from a program. The commands for Microsoft Graph come from the module Microsoft.Graph.Authentication, a free add-on for PowerShell from Microsoft, which IT installs on each PC together with the script.

The whole script is shown below in eight parts, in the same order as in the file:

| Part | What it does |
|---|---|
| 1. Description and parameter | Tells people what the script is for, and names its one choice, `-Now` |
| 2. Settings, folders and log lines | Reads the settings file and makes the folders for animations and the queue |
| 3. Sign in | Signs in as the person who uses the PC |
| 4. The site and its lists | Finds the Friskvård site and reads the rows of a list |
| 5. The queue | Saves each answer as a file first, then sends it to History |
| 6. The person's settings | Reads the person's own row, the days and the chosen movements |
| 7. The animations | Downloads each animation once and keeps it on the PC |
| 8. The day's reminders | Waits for each time, shows the pop-up and saves the answer |

**Part 1: Description and parameter.** The description lists the four steps of the script. The parameter `-Now` is a switch: a choice that is either on or off. When it is on, the script shows one reminder at once instead of waiting for the chosen times. This is how the script is tried by hand in Section 8.5.

```powershell
<#
.SYNOPSIS
    Shows the person's movement breaks during the day and saves each answer in SharePoint.

.DESCRIPTION
    1. Signs in to SharePoint as the person who uses the PC (the app registration "Rörelsepaus").
    2. Reads the person's own row in the list Settings: movements, times, days and Active.
    3. Waits for each chosen time of today and shows the pop-up (Show-ActivityReminder.ps1).
       "Senare" shows the same reminder again after 10 minutes.
    4. Saves each answer (Klar or Hoppade över) as a new row in the list History.

    Each answer is first written to a small file on the PC (the queue) and then sent to SharePoint.
    If SharePoint cannot be reached, the file stays and is sent again before the next reminder,
    so no answer is lost.

.EXAMPLE
    .\Start-ActivityReminder.ps1          # the normal day: waits for the chosen times
    .\Start-ActivityReminder.ps1 -Now     # shows one reminder at once, to try it
#>
param(
    # Show one reminder at once instead of waiting for the chosen times.
    [switch] $Now
)
```

**Part 2: Settings, folders and log lines.** The script reads the settings file from Section 8.3 and makes two folders in the person's own folder on the PC.

```powershell
# No progress bars: the download of an animation would otherwise cover the top of the window.
$ProgressPreference = 'SilentlyContinue'

# --- Settings and folders -----------------------------------------------------
# The tenant, the app registration and the site are kept in a small settings file next to the script.
$config = Get-Content -Path "$PSScriptRoot\ActivityReminder.config.json" -Raw -Encoding UTF8 | ConvertFrom-Json

# The person's own folder on the PC: the animations and the answers that are not sent yet.
$dataFolder  = Join-Path $env:LOCALAPPDATA 'ActivityReminder'
$gifFolder   = Join-Path $dataFolder 'gifs'
$queueFolder = Join-Path $dataFolder 'queue'
New-Item -ItemType Directory -Force -Path $gifFolder, $queueFolder | Out-Null

function Write-ReminderLog($message) {
    Write-Host "$(Get-Date -Format 'HH:mm:ss')  $message"
}
```

- `$ProgressPreference = 'SilentlyContinue'`: hides the progress bar that PowerShell shows while a file is downloaded.
- `$PSScriptRoot`: the folder where the script itself is saved. The settings file is next to it.
- `$env:LOCALAPPDATA`: the person's own folder for program data on the PC, for example `C:\Users\<name>\AppData\Local`. Each person who signs in to the PC has their own, so Elin's queue is never mixed with Jonas's.
- `gifs` keeps the animations, `queue` keeps the answers that are not sent yet.
- `Write-ReminderLog`: writes one line with the time in front, for example `10:30:04  Signed in as ...`. These are the lines seen in the figures of Section 8.5.

**Part 3: Sign in.** `Connect-MgGraph` signs in with the app registration from Section 8.1 and asks for the two permissions from Figure 32. If Windows already knows the person who signed in to the PC, it happens without any window. Otherwise, a normal Microsoft sign-in window opens once.

```powershell
# --- Sign in to SharePoint as the person ---------------------------------------
# Connect-MgGraph signs in with the app registration "Rörelsepaus". If Windows already knows the
# person, it happens without a window. Otherwise a normal Microsoft sign-in window opens once.
Import-Module Microsoft.Graph.Authentication
try {
    Connect-MgGraph -TenantId $config.TenantId -ClientId $config.ClientId `
        -Scopes 'User.Read', 'Sites.Selected' -NoWelcome -WarningAction SilentlyContinue -ErrorAction Stop
}
catch {
    Write-ReminderLog "Sign-in needed: $($_.Exception.Message)"
    exit 1
}
$me = (Get-MgContext).Account
Write-ReminderLog "Signed in as $me"
```

- `-TenantId` and `-ClientId`: the two IDs from the settings file.
- `-Scopes 'User.Read', 'Sites.Selected'`: the two permissions from Figure 32. The script cannot ask for more than the app registration allows.
- `try` and `catch`: if the sign-in fails, the script writes one line and stops, instead of showing a red error.
- `exit 1`: stops the script with the number 1, which means "something went wrong". Number 0 means "all is well".
- `$me`: the account that signed in, for example `elin.nystrom@...`. It is used in Part 6 to find the person's row.

**Part 4: The site and its lists.** The script finds the Friskvård site from its address, and then reads lists from it.

```powershell
# The site Friskvård, found from its web address.
$siteUri = [uri] $config.SiteUrl
try {
    $site = Invoke-MgGraphRequest -Method GET -Uri "v1.0/sites/$($siteUri.Host):$($siteUri.AbsolutePath)" -ErrorAction Stop
}
catch {
    Write-ReminderLog "SharePoint not reachable, no reminders can be read: $($_.Exception.Message)"
    exit 1
}
$siteApi = "v1.0/sites/$($site.id)"

function Get-ListRows($listName) {
    # Reads all rows of a list that the person may see. SharePoint gives them in pages.
    $rows = @()
    $uri  = "$siteApi/lists/$listName/items?expand=fields&`$top=200"
    while ($uri) {
        $page  = Invoke-MgGraphRequest -Method GET -Uri $uri -ErrorAction Stop
        $rows += $page.value | ForEach-Object { $_.fields }
        $uri   = $page.'@odata.nextLink'
    }
    return $rows
}
```

- `Invoke-MgGraphRequest -Method GET`: asks Microsoft Graph for something. GET means "read".
- `$site.id`: the ID of the site. All the following requests use it.
- `Get-ListRows`: reads all rows of one list. SharePoint gives the rows in pages of up to 200, so the function asks for the next page (`@odata.nextLink`) until there are no more.
- Because of the item-level permissions from Section 5.3, SharePoint returns only the rows that the person may see. The script never sees anyone else's settings.

**Part 5: The queue.** Two functions keep the answers safe. `Save-Answer` writes one answer to a file in the queue and then calls `Send-Queue`. `Send-Queue` sends every file in the queue to the list History, oldest first.

```powershell
# --- The answers: first to the queue, then to History --------------------------
function Send-Queue {
    # Sends every answer in the queue to the list History. A sent answer is removed from the queue.
    # If one fails, the rest wait for the next try.
    foreach ($file in Get-ChildItem -Path $queueFolder -Filter '*.json' | Sort-Object Name) {
        $answer = Get-Content -Path $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
        $body = @{ fields = @{
                Title        = $answer.Movement
                ReminderTime = $answer.ReminderTime
                Answer       = $answer.Answer
                AnsweredAt   = $answer.AnsweredAt
                Computer     = $answer.Computer
            } } | ConvertTo-Json
        try {
            Invoke-MgGraphRequest -Method POST -Uri "$siteApi/lists/History/items" `
                -Body ([Text.Encoding]::UTF8.GetBytes($body)) -ContentType 'application/json; charset=utf-8' -ErrorAction Stop | Out-Null
            Remove-Item -Path $file.FullName
            Write-ReminderLog "Answer saved in History: $($answer.Movement), $($answer.Answer)"
        }
        catch {
            Write-ReminderLog "SharePoint not reachable, the answer waits in the queue: $($_.Exception.Message)"
            return
        }
    }
}

function Save-Answer($movement, $reminderTime, $result) {
    # Writes one answer to the queue as a small file, then tries to send the queue at once.
    $answer = [pscustomobject]@{
        Movement     = $movement
        ReminderTime = $reminderTime.ToUniversalTime().ToString('o')
        Answer       = $result.Answer
        AnsweredAt   = $result.AnsweredAt.ToUniversalTime().ToString('o')
        Computer     = $env:COMPUTERNAME
    }
    $file = Join-Path $queueFolder ("{0:yyyyMMdd-HHmmss-fff}.json" -f (Get-Date))
    $answer | ConvertTo-Json | Set-Content -Path $file -Encoding UTF8
    Send-Queue
}
```

- `Sort-Object Name`: the file names start with the date and time, so sorting by name sends the oldest answer first.
- `fields = @{ ... }`: the five columns of History from Section 4.3. The column **Title** is the internal name of the column Movement.
- `-Method POST`: adds a new row. POST means "create".
- `UTF8.GetBytes`: sends the text as UTF-8, so that Swedish letters such as å, ä and ö arrive correctly, for example "Hoppade över".
- `Remove-Item`: the file is removed only after SharePoint has saved the row.
- `return` inside `catch`: if one answer cannot be sent, the others are not tried either. They all wait for the next try.
- `ToUniversalTime().ToString('o')`: the times are saved in world time (UTC) with a `Z` at the end, for example `2026-11-24T09:30:56Z` for 10:30:56 in Stockholm. SharePoint shows them in Swedish time again.
- `$env:COMPUTERNAME`: the name of the PC, saved in the column Computer.

**Part 6: The person's settings.** The script reads the person's own row in Settings and decides if there is anything to do today.

```powershell
# --- Read the person's settings ---------------------------------------------------
# Item-level permissions mean that the person only gets their own row back.
try {
    $mine = Get-ListRows 'Settings' | Where-Object { $_.Title -eq $me } | Select-Object -First 1
}
catch {
    Write-ReminderLog "SharePoint not reachable, no reminders can be read: $($_.Exception.Message)"
    exit 1
}
if (-not $mine -or -not $mine.Active) {
    Write-ReminderLog 'The reminder is not turned on in the app. Nothing to do.'
    Send-Queue
    exit 0
}

$swedishDays = 'Sön', 'Mån', 'Tis', 'Ons', 'Tor', 'Fre', 'Lör'   # Sunday first, like .NET
$today = $swedishDays[[int](Get-Date).DayOfWeek]
if (-not $Now -and $today -notin $mine.Days) {
    Write-ReminderLog "No reminders on $today."
    Send-Queue
    exit 0
}

# The chosen movements, with their instructions and animations, from the list Movements.
$chosenIds = @($mine.Movements | ForEach-Object { $_.LookupId })
$movements = @(Get-ListRows 'Movements' | Where-Object { [int] $_.id -in $chosenIds })
if ($movements.Count -eq 0) {
    Write-ReminderLog 'No movements are chosen in the app. Nothing to do.'
    Send-Queue
    exit 0
}
Write-ReminderLog "Movements: $($movements.Title -join ', ')"
```

- `Where-Object { $_.Title -eq $me }`: the row whose column UserEmail is the person's account (Section 4.2). Title is the internal name of the column UserEmail, the name SharePoint uses behind the scenes.
- `-not $mine -or -not $mine.Active`: if the person has no row, or has turned the reminder off in the app, the script stops at once. This is what makes the app a free choice for each person (Section 2.2).
- `$swedishDays`: the days as they are saved by the app, from Sunday (`Sön`) to Saturday (`Lör`), in the same order as Windows counts them. `$today` is today's day, for example `Tis` for a Tuesday.
- `$mine.Movements.LookupId`: the movements in Settings are links to rows in the list Movements. `LookupId` is the number of each linked row, so the script picks exactly those rows from Movements.
- `Send-Queue` before each `exit`: even on a day without reminders, answers from an earlier day that are still waiting are sent.

**Part 7: The animations.** The animations are kept in the library Movement GIFs on the site (Section 4.1). The script downloads each animation the first time it is needed and keeps it in the folder `gifs`. The next time, it uses the file on the PC.

```powershell
function Get-GifPath($movement) {
    # Downloads the animation from the library Movement GIFs once, and keeps it on the PC.
    # A new movement from Karin therefore works without a new installation.
    if (-not $movement.GIF) { return 'none' }     # the pop-up then shows the text without a picture
    $fileName = [uri]::UnescapeDataString(([uri] $movement.GIF.Url).Segments[-1])
    $path = Join-Path $gifFolder $fileName
    if (-not (Test-Path -LiteralPath $path)) {
        $library = Invoke-MgGraphRequest -Method GET -Uri "$siteApi/lists/Movement GIFs/drive"
        Invoke-MgGraphRequest -Method GET -Uri "v1.0/drives/$($library.id)/root:/$($fileName):/content" -OutputFilePath $path
    }
    return $path
}
```

- `return 'none'`: if a movement has no animation, the pop-up shows the name and the instructions without a picture, as explained in Section 7.1, Part 4.
- `UnescapeDataString`: turns the end of the link into a normal file name, for example `nackrullning.gif`.
- `-OutputFilePath`: saves the downloaded file on the PC.
- Because the animations come from the site, a new movement that Karin adds works on every PC without a new installation.

**Part 8: The day's reminders.** This part waits for each chosen time of the day and shows the reminder.

```powershell
# --- The day's reminders ----------------------------------------------------------
if ($Now) {
    $times = @(Get-Date)
}
else {
    $times = @($mine.Times | Sort-Object | ForEach-Object { [datetime]::ParseExact($_, 'HH:mm', $null) })
    Write-ReminderLog "Times today: $($mine.Times -join ', ')"
}

$number = 0
foreach ($time in $times) {
    if ($time -lt (Get-Date).AddMinutes(-1)) { continue }          # this time has already passed today

    Send-Queue                                                       # answers that are still waiting
    $wait = ($time - (Get-Date)).TotalSeconds
    if ($wait -gt 0) { Start-Sleep -Seconds $wait }

    # The movements take turns: the first time shows the first movement, the next time the next one.
    $movement = $movements[$number % $movements.Count]
    $number++
    $gifPath = Get-GifPath $movement
    Write-ReminderLog "Reminder: $($movement.Title)"

    do {
        $result = & "$PSScriptRoot\Show-ActivityReminder.ps1" -Movement $movement.Title `
            -Instructions $movement.Instructions -GifPath $gifPath
        if ($result.Answer -eq 'Senare') {
            Write-ReminderLog 'Senare: the reminder comes back in 10 minutes.'
            Start-Sleep -Seconds 600
        }
    } while ($result.Answer -eq 'Senare')

    Save-Answer $movement.Title $time $result
}

Write-ReminderLog 'No more reminders today.'
```

- With `-Now`, there is one reminder at once. Otherwise, the chosen times are read from Settings, for example `15:00` and `16:00`.
- `continue`: a time that has already passed today is skipped. When Elin signs in at 15:30, she gets only the reminder at 16:00.
- `Start-Sleep`: the script waits without using the PC until the time comes.
- `$number % $movements.Count`: the movements take turns. With two movements, the first time shows the first movement, the second time the second one, and so on.
- `do { ... } while`: if Elin clicks Senare, the script waits 600 seconds (10 minutes) and shows the same reminder again. Only Klar or Hoppade över ends the loop and is saved.

### 8.5 Trying It as Elin: One Click, One New Row in History

To try the script, Windows PowerShell is opened in the project folder on Elin's PC, and the script is started with `-Now`:

```powershell
.\App\Start-ActivityReminder.ps1 -Now
```

The script signs in, reads Elin's settings and shows the pop-up (Figure 35):

1. The command with `-Now`.
2. **Signed in as elin.nystrom@...**: the script works as Elin.
3. **Movements: Nackrullning, Axellyft**: the two movements Elin chose in the app in Section 6.6.
4. **Reminder: Nackrullning**: the first of her movements is shown.
5. The pop-up from Section 7.

![The script signs in as Elin and shows her first movement](Screenshots/powershell-signin-popup-elin.png)

*Figure 35. The script signs in as Elin, reads her two movements and shows the first one.*

Elin clicks **Klar**. The pop-up closes and the script saves the answer (Figure 36):

1. **Answer saved in History: Nackrullning, Klar**: the answer went through the queue and was saved in SharePoint at once.
2. **No more reminders today**: with `-Now` there is only one reminder, so the script ends.

![The answer Klar is saved in History](Screenshots/powershell-signin-answer-saved.png)

*Figure 36. The answer is saved in History within a second of the click.*

**Where the answer is.** The answer is now a row in the list History on the Friskvård site, seen here by Elin in her browser (Figure 37):

1. The list **History** in the menu of the site.
2. The new row: **Nackrullning**, planned for **10:30**, answer **Klar**, the PC where it appeared, and **Elin Nyström** in the column Created By. The other rows are Elin's earlier answers from the same morning.

![The new row in History](Screenshots/sharepoint-history-first-answer.png)

*Figure 37. Elin's answer as a new row in the list History.*

Because of the item-level permissions from Section 5.3, Elin sees only her own answers in this list. Jonas and Sanna see none of them.

### 8.6 When the Network Is Gone: No Answer Is Lost

Section 8.4 explained the queue. To check it, the Wi-Fi of Elin's PC was turned off while the pop-up was open, and Elin clicked **Klar**. The script could not reach SharePoint (Figure 38):

1. **SharePoint not reachable, the answer waits in the queue**: the script could not save the answer, so the answer stays in the queue. The text after the colon is the error message from Windows.

![The answer waits in the queue](Screenshots/powershell-offline-answer-queued.png)

*Figure 38. Without the network, the answer waits in the queue.*

**Where the answer waits.** The answer is now a small file in Elin's own folder on the PC, opened here in a text editor (Figure 39):

1. The folder **ActivityReminder > queue** and the file. Its name is the date and time of the click: 24 November 2026, 10:31:08.
2. The answer with the same five values as the columns of History. The times are in world time (UTC), so `09:30:56Z` is 10:30:56 in Stockholm.

![The waiting answer as a file in the queue](Screenshots/explorer-queue-waiting-answer.png)

*Figure 39. The waiting answer, saved as a small file on the PC.*

As long as the network was off, the script could not start a new reminder either. It could not read Elin's settings, so it wrote one clear line and stopped (Figure 40):

1. **SharePoint not reachable, no reminders can be read.**

![Without the network, the script stops with one clear line](Screenshots/powershell-offline-start.png)

*Figure 40. Without the network, the script stops with one clear line.*

When the Wi-Fi was back on, the script was started again. Before it showed the new reminder, it sent the waiting answer (Figure 41):

1. **Answer saved in History: Nackrullning, Klar**: the waiting answer from 10:31 is sent first.
2. **Reminder: Nackrullning**: only then is the new reminder shown.
3. **Answer saved in History: Nackrullning, Klar**: the new answer is saved at once.

![The waiting answer is sent before the new reminder](Screenshots/powershell-queue-sent-first.png)

*Figure 41. The waiting answer is sent first, then the new reminder is shown.*

The queue folder is empty again, because every file that is saved in SharePoint is removed (Figure 42):

1. The same folder, **ActivityReminder > queue**.
2. **This folder is empty.**

![The queue is empty again](Screenshots/explorer-queue-empty.png)

*Figure 42. After sending, the queue is empty.*

Both answers are now in the list History (Figure 43):

1. The answer that waited in the queue: planned for **10:30**, answered at **10:31**. It was saved later, but with the time of the click.
2. The new answer from **10:35**.

![Both answers in History](Screenshots/sharepoint-history-queued-answer.png)

*Figure 43. The waiting answer and the new one, both in History.*

The answer that was given without the network reached SharePoint with its correct times, as soon as the network was back. No answer was lost.

The reminder now works end to end for Elin. The script signs in as her with an app registration that only opens the Friskvård site and only works for the staff group, shows her own movements, and saves every answer in her own rows in History, even when the network is gone for a while. The script was started by hand with `-Now` in this section, while in daily use it must start by itself when Elin signs in to Windows.

## 9. My Week: Elin Sees Her Own Answers

At the end of Section 8, every answer Elin gives in the pop-up is saved in the list History. But Elin never opens SharePoint lists in her work day. The place she knows is the app, so the app gets a second screen, **Min vecka** (my week). It shows her own answers since Monday: how many breaks she did, how many she skipped, and one row for each answer.

### 9.1 A Second Screen That Reads History

**The app needs the list History.** It is added in the same way as Movements and Settings in Section 6.1 ([Figures 19](Screenshots/powerapps-choose-lists.png) and [20](Screenshots/powerapps-data-two-lists.png)). The Data pane now shows three lists. Like the other two, History is read with the SharePoint connection of the person who uses the app.

**A new screen, MyWeekScreen.** It is added with **New screen** > **Blank**. Like the settings screen, it gets an OnVisible formula, which runs each time the screen opens (Figure 44):

1. **MyWeekScreen** in the Tree view.
2. The property **OnVisible**.
3. The formula, in two parts:

```
Set(varWeekStart, DateAdd(Today(), 1 - Weekday(Today(), StartOfWeek.Monday), TimeUnit.Days));
ClearCollect(colWeek, Filter(History, 'Created By'.Email = User().Email, ReminderTime >= varWeekStart))
```

![The OnVisible formula of MyWeekScreen](Screenshots/powerapps-myweek-onvisible.png)

*Figure 44. The formula that runs when the screen opens.*

- **The first part finds Monday.** `Weekday(Today(), StartOfWeek.Monday)` gives the number of the day in the week, 1 for Monday and 6 for Saturday. `DateAdd` goes back that many days minus one. On Saturday 28 November, it goes back 5 days, to Monday 23 November. The date is kept in the variable `varWeekStart`.
- **The second part reads the week's answers.** `Filter` takes the rows of History that were created by the person who uses the app (`'Created By'.Email = User().Email`) and that belong to this week (`ReminderTime >= varWeekStart`). The rows are kept in the collection `colWeek`.

**Why the filter asks for the person's own rows.** Section 5 already makes sure that SharePoint gives each person only their own rows. This is not true for the site owners: the developer of the app and Karin may see all rows. Without the check on Created By, their own "Min vecka" would show the answers of the whole hospital.

**Why the filter is done by SharePoint, not by the app.** A filter can work in two ways. Either the app sends the question to SharePoint, and SharePoint sends back only the matching rows. Or the app fetches the rows and checks them itself. In the second way, the app fetches at most 500 rows (2000 at most, if the setting is raised), so all answers after that would simply be missing, without any error. Sending the question to SharePoint is called **delegation**. Power Apps marks a formula that cannot be delegated with a yellow warning triangle.

Both checks in this filter, "is equal to" on the e-mail and "is later than" on a date, can be delegated, so there is no warning, and the filter works the same with ten answers or a hundred thousand. Counting is different: `CountIf` directly on the list History cannot be delegated. This is why the screen first puts the week's answers into the small collection `colWeek`, and then counts inside the collection. One person has at most a few dozen answers in a week, far below the limit.

### 9.2 The Controls of the Screen

The screen has seven controls (Figure 45):

1. The controls in the Tree view, under MyWeekScreen.
2. The screen in Power Apps Studio. The date after "från måndag" is still empty, because OnVisible runs only when the screen is opened, not while it is built.

![The controls of MyWeekScreen in Power Apps Studio](Screenshots/powerapps-myweek-controls.png)

*Figure 45. The new screen and its controls.*

- **lblTitle** is the heading "Min vecka".
- **lblWeekInfo** shows the week number and the Monday, for example "Vecka 48, från måndag 23 november". `ISOWeekNum` gives the week number that is used in Sweden, and `"sv-SE"` writes the month in Swedish.
- **lblDone** and **lblSkipped** count the answers in `colWeek` with `CountIf`: green for Klar, grey for Hoppade över.
- **galWeek** is a gallery with one row for each answer, the newest first (`Sort ... SortOrder.Descending`). Each row shows the planned time of the reminder, the movement and the answer. Klar is written in green.
- **lblEmpty** says "Inga svar den här veckan ännu." (no answers this week yet). It is only visible when `colWeek` is empty (`IsEmpty`).
- **btnBack** "Tillbaka" (back) opens the settings screen again (`Navigate`).

On the settings screen, a new button **btnMyWeek** "Min vecka" opens the new screen. Both new buttons are white with a blue frame, so that the blue button Spara stays the main button.

All properties that were set, as text:

| Control | Property | Formula |
|---|---|---|
| MyWeekScreen | OnVisible | the formula in Section 9.1 |
| lblWeekInfo | Text | `"Vecka " & ISOWeekNum(Today()) & ", från måndag " & Text(varWeekStart, "d mmmm", "sv-SE")` |
| lblDone | Text | `"Klar: " & CountIf(colWeek, Answer.Value = "Klar")` |
| lblSkipped | Text | `"Hoppade över: " & CountIf(colWeek, Answer.Value = "Hoppade över")` |
| galWeek | Items | `Sort(colWeek, ReminderTime, SortOrder.Descending)` |
| lblWhen (in galWeek) | Text | `Text(ThisItem.ReminderTime, "ddd d mmm HH:mm", "sv-SE")` |
| lblMovement (in galWeek) | Text | `ThisItem.Movement` |
| lblAnswer (in galWeek) | Text | `ThisItem.Answer.Value` |
| lblAnswer (in galWeek) | Color | `If(ThisItem.Answer.Value = "Klar", RGBA(16, 124, 65, 1), RGBA(96, 94, 92, 1))` |
| lblEmpty | Visible | `IsEmpty(colWeek)` |
| btnBack | OnSelect | `Navigate(SettingsScreen, ScreenTransition.None)` |
| btnMyWeek (on SettingsScreen) | OnSelect | `Navigate(MyWeekScreen, ScreenTransition.None)` |

`Answer.Value` is needed because Answer is a choice column: the choice itself is a small record, and `.Value` is its text.

### 9.3 Elin Opens Her Week

After the app was published again, Elin opened it in her browser, as in Section 6.6. The settings screen now has the new button (Figure 46):

1. **Min vecka**, next to Spara.
2. Elin's account, Elin Nyström.

![Elin's settings screen with the new button Min vecka](Screenshots/powerapps-settings-min-vecka-elin.png)

*Figure 46. The button Min vecka on Elin's settings screen.*

Elin clicked **Min vecka** (Figure 47):

1. **Vecka 48, från måndag 23 november**: the week starts on Monday.
2. **Klar: 5** and **Hoppade över: 3**.
3. Her eight answers from Tuesday 24 November, the newest at the top. These are the same eight rows as in the list History in Section 8 ([Figure 43](Screenshots/sharepoint-history-queued-answer.png)), also the answer that first waited in the queue (10:30, Klar).
4. **Tillbaka** goes back to the settings.

![Elin's week with five done and three skipped breaks](Screenshots/powerapps-myweek-elin.png)

*Figure 47. Elin sees her own week: five breaks done, three skipped.*

The same screen was opened by the developer of the app, with an account that is a site owner and may see all rows in History (Figure 48):

1. **Klar: 0** and **Hoppade över: 0**.
2. **Inga svar den här veckan ännu.**

![The developer's week is empty](Screenshots/powerapps-myweek-developer-empty.png)

*Figure 48. The developer has no answers of their own, so the week is empty, even though they may see Elin's rows in the list.*

Elin sees exactly her own answers, with the right counts, and a site owner does not see Elin's answers in the app. The screen works as expected.

The app now has two screens: one where Elin chooses her breaks, and one where she sees what she did with them. Her answers go from the pop-up to History and back to her in the app, and each person sees only their own week.

## 10. Task Scheduler: The Reminder Starts by Itself

At the end of Section 8, the script was still started by hand. In daily use, nobody will do that: Elin signs in to a PC at the start of her shift, and from then on the reminders must simply come. This section shows how Windows starts the script by itself for each person who signs in.

**Why Task Scheduler.** Task Scheduler is the part of Windows that starts programs at a set moment, for example at a certain time or when someone signs in. It is on every Windows PC, so nothing extra must be installed. IT can also see in it when a task ran and how it ended, which is useful when a person says that the reminder did not come.

**One task for the whole PC.** The hospital PCs are shared: on one shift Elin signs in, on the next one a colleague. So the task is not made for one person, but for every person who signs in. Each person then gets their own run of the script, with their own sign-in and their own settings from the app. A person who has not turned the reminder on in the app gets nothing: the script sees this and ends at once (Section 8.4).

| Part | Set by | Where |
|---|---|---|
| The script files | IT, with admin rights on the PC | `C:\Program Files\ActivityReminder` |
| The task ActivityReminder | IT, with admin rights on the PC | Task Scheduler Library |
| Turning the reminder on or off | Each person | The app (Section 6) |

**Where the script lives.** The three files from Sections 7 and 8 (`Start-ActivityReminder.ps1`, `Show-ActivityReminder.ps1` and the settings file) are copied to `C:\Program Files\ActivityReminder`. Program Files is the normal place for programs on a PC. Every person can run what is there, but only an admin can change it, so nobody can change the script by mistake.

### 10.1 The Task: At Sign-in, for Every Person

The task is made in Task Scheduler with **Create Task** and named **ActivityReminder**, with the description "Starts the movement break reminder for the person who signs in."

**Who it runs for.** On the tab General, the task is set to run as the group **Users** (Figure 49):

1. The group **Users** of the PC. Every person who signs in to the PC is a member of it.

![The task runs for the group Users](Screenshots/taskscheduler-group-users.png)

*Figure 49. The group Users is chosen, so the task works for every person on the PC.*

The option **Run only when user is logged on** stays on. The script then runs in the person's own session, on their screen, and the pop-up can appear. A task that runs without anyone signed in could not show a window to anybody.

**When it starts.** On the tab Triggers, a new trigger is added (Figure 50):

1. **At log on**: the task starts when someone signs in to Windows.
2. **Any user**: for every person, not only for one.
3. **Enabled**.

![The trigger At log on, for any user](Screenshots/taskscheduler-trigger-at-log-on.png)

*Figure 50. The task starts each time any person signs in.*

**What it starts.** On the tab Actions, the task starts PowerShell with the script (Figure 51):

1. Program/script: **conhost.exe**.
2. The arguments, here shown in full:

   ```
   --headless powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "C:\Program Files\ActivityReminder\Start-ActivityReminder.ps1"
   ```

3. The action in the list of the task.

![The action starts PowerShell without a window](Screenshots/taskscheduler-action-conhost.png)

*Figure 51. The action starts the script with PowerShell, without a window.*

- `conhost.exe --headless`: starts PowerShell without any window. Why this is needed is shown in Section 10.2.
- `-NoProfile`: PowerShell skips the person's own start settings, so the script runs the same way for everybody.
- `-ExecutionPolicy RemoteSigned`: scripts on the PC itself may run, but scripts that come from the internet must be signed.
- `-File`: the script to run.

**On battery, too.** On the tab Conditions, two settings are turned off (Figure 52):

1. **Start the task only if the computer is on AC power** is off. Some hospital PCs are laptops on trolleys. With this setting on, the reminder would never start on battery.
2. **Stop if the computer switches to battery power** is off too, so the reminder does not stop when the laptop is unplugged during the day.
3. **Start only if the following network connection is available** stays off. Right after the sign-in, the network is often not ready yet. With this setting on, Task Scheduler would skip the task completely. Instead, the script itself waits for the network (see below).

![The conditions of the task](Screenshots/taskscheduler-conditions.png)

*Figure 52. The task also starts on battery and without waiting for the network.*

On the tab Settings, the defaults stay. One of them matters: **If the task is already running: Do not start a new instance**, so a person never gets two scripts and every reminder twice.

**The script waits for the network.** In Section 8.6, the script stopped at once when SharePoint could not be reached ([Figure 40](Screenshots/powershell-offline-start.png)). At the start of a shift this would happen too often, because the Wi-Fi connects a few seconds after the sign-in. So this part of the script was changed: it now tries again every 30 seconds, for at most 10 minutes, before it writes the line from Figure 40 and stops.

```powershell
# The site Friskvård, found from its web address.
# Right after the Windows sign-in, the network is often not ready yet. So the script tries again
# every 30 seconds, for at most 10 minutes, before it gives up.
$siteUri = [uri] $config.SiteUrl
$tries = 0
while (-not $site) {
    try {
        $site = Invoke-MgGraphRequest -Method GET -Uri "v1.0/sites/$($siteUri.Host):$($siteUri.AbsolutePath)" -ErrorAction Stop
    }
    catch {
        $tries++
        if ($tries -ge 20) {
            Write-ReminderLog "SharePoint not reachable, no reminders can be read: $($_.Exception.Message)"
            exit 1
        }
        if ($tries -eq 1) { Write-ReminderLog 'SharePoint not reachable yet. Trying again every 30 seconds.' }
        Start-Sleep -Seconds 30
    }
}
```

- `while (-not $site)`: repeat as long as the site is not found.
- `$tries++`: count the tries. After 20 tries (20 times 30 seconds is 10 minutes), the script gives up.
- `Start-Sleep -Seconds 30`: wait 30 seconds before the next try.

### 10.2 The First Run: The Reminder Comes, but a Window Stays Open

To try the task without signing out, it is started with **Run** (right-click on the task). Run starts exactly the same action as the sign-in. Elin's settings in the app had Saturday and 12:30.

In the first version, the action started PowerShell directly, with the option `-WindowStyle Hidden`, which should hide its window. The reminder came at 12:30, but a black PowerShell window was open on the screen the whole time (Figure 53):

1. The PowerShell window, open since the task started at 12:07.
2. The pop-up at 12:30, with the movement Handledscirklar.

![The pop-up came, but a PowerShell window stayed open](Screenshots/powershell-popup-window-visible.png)

*Figure 53. The reminder works, but a PowerShell window is open all day.*

Elin clicked **Klar**, and the window showed that the whole chain worked (Figure 54):

1. **Reminder: Handledscirklar** at 12:30:02, and **Answer saved in History** at 12:33:59.

![The answer is saved in History](Screenshots/powershell-task-answer-saved.png)

*Figure 54. The task started the script, which showed the reminder and saved the answer.*

**Why the window is a problem.** A window that is open all day takes space on a small screen, and it looks like a program that is waiting for something. Worse: if Elin closes it, the script stops, and she gets no more reminders that day.

**Why the window was not hidden.** In Windows 11, a program such as PowerShell no longer opens in the old console window, but in the new **Windows Terminal**. Windows Terminal does not follow `-WindowStyle Hidden`, so the window stays.

*Solution: start PowerShell through the old console host without a window.* `conhost.exe` is the old console window of Windows, which is still part of Windows 11. With `--headless`, it runs PowerShell without showing any window at all. The action was changed to the version in [Figure 51](Screenshots/taskscheduler-action-conhost.png).

### 10.3 Testing the Fix: No Window, the Task Keeps Running

The task was started again with **Run**. This time, no window appeared at all. Task Scheduler shows that the task runs (Figure 55):

1. **ActivityReminder** is **Running**, started at 12:38:18. The script waits in the background for Elin's next reminder.
2. The tab **History**, which lists everything Task Scheduler did with the task. It was turned on with **Enable All Tasks History** in the right pane.
3. The events of this start, read from the bottom up: the task process was created (129), the task started (100), the action started (200), and the task was started by a user with Run (110).

![The task runs without a window](Screenshots/taskscheduler-history-hidden-run.png)

*Figure 55. The task runs in the background, and the History shows each step of its start.*

The reminder now starts by itself, runs without any window, and works on battery. The expected result was reached.

Elin no longer has to do anything on the PC: she signs in, and her reminders come at the times she chose in the app. The same task serves every person who signs in to the PC, each with their own settings and their own answers.

## 11. Event Viewer: IT Can See What the Reminder Does

Since Section 10, the reminder runs by itself and without any window. This is good for Elin, but it raises a new question for IT: when a person says "my reminder did not come today", where can IT look?

### 11.1 The Question: Did the Reminder Really Come?

Task Scheduler only knows the outside of the script. Its History shows when the task started and when it ended, but not what happened in between. At 13:00 the task was started with **Run** (Figure 56):

1. **ActivityReminder** is **Ready** again, last run at 13:00:36, with "The operation completed successfully".
2. The events of this run, from the bottom up: the task process was created (129), the task started (100), the action started (200), the task was started by a user with Run (110). At 13:01:54 the action ended (201), and the task was completed (102).

![The Task Scheduler History of the run at 13:00](Screenshots/taskscheduler-history-run-1300.png)

*Figure 56. Task Scheduler shows that the script ran for about one minute, but not what it did.*

"Completed successfully" only means that PowerShell ended without a crash. The same words would appear if the script stopped at once because the reminder is turned off in the app, or because the day is not one of Elin's days. So Task Scheduler cannot answer the question.

For the support team, this means:

- **No answer from the PC:** IT cannot see if the pop-up was shown, if the answer was saved, or why nothing happened.
- **The window is gone:** the lines that the script wrote in Section 8 were only visible in the PowerShell window, which is now hidden.

### 11.2 The Fix: Each Step Is Written to the Windows Log

**Event Viewer** is the place in Windows where programs write what they do. Each line there is called an **event**. An event has a time, a **source** (the name of the program that wrote it), an **event ID** (a number for the kind of event) and a **level**: Information, Warning or Error. IT already uses Event Viewer for other programs, so it is the natural place for the reminder too.

*Solution: the same lines, also in the Windows log.* The script already had one small function that writes every line to the screen (Section 8). This function was changed so that it also writes the line as an event in the log **Application**, with the source **ActivityReminder**:

```powershell
function Write-ReminderLog($message, $eventId, $level = 'Information') {
    # Writes one line to the screen and the same text as an event in the Windows Application log,
    # where IT can read it in Event Viewer (source ActivityReminder).
    # Event IDs: 1000-1099 normal steps, 2000-2099 warnings, 3000-3099 errors.
    Write-Host "$(Get-Date -Format 'HH:mm:ss')  $message"
    try {
        Write-EventLog -LogName Application -Source 'ActivityReminder' -EventId $eventId -EntryType $level `
            -Message $message -ErrorAction Stop
    }
    catch {
        # The source is registered once per PC by IT. Without it, the reminder still works.
    }
}
```

- `Write-EventLog`: writes one event to a Windows log.
- `-EventId` and `-EntryType`: the number and the level of the event.
- `try` and `catch`: if the event cannot be written, the reminder still goes on. A problem with the log must never stop Elin's breaks.

Each place in the script that writes a line now also gives its own event ID. The numbers are grouped, so IT sees the kind of event from the number alone:

| Event ID | Level | Text in the event | Meaning |
|---|---|---|---|
| 1000 | Information | Signed in as ... | The script signed in as the person. |
| 1001 | Information | Movements: ... | The movements chosen in the app. |
| 1002 | Information | Times today: ... | The times of today's reminders. |
| 1003 | Information | Reminder: ... | The pop-up was shown. |
| 1004 | Information | Senare: ... | The person clicked Senare. |
| 1005 | Information | Answer saved in History: ... | The answer reached SharePoint. |
| 1010 | Information | The reminder is not turned on in the app. | Nothing to do for this person. |
| 1011 | Information | No reminders on ... | Today is not one of the chosen days. |
| 1012 | Information | No movements are chosen in the app. | Nothing to do for this person. |
| 1013 | Information | No more reminders today. | The script ended normally. |
| 2001 | Warning | SharePoint not reachable yet. ... | The network was not ready; the script tries again (Section 10.1). |
| 2002 | Warning | SharePoint not reachable, the answer waits in the queue. | The answer is kept on the PC (Section 8). |
| 3001 | Error | Sign-in needed: ... | The person must sign in once. |
| 3002 | Error | SharePoint not reachable, no reminders can be read. | No reminders today on this PC. |

**The answer itself is not in the log.** Event 1005 names the movement, but not whether the person clicked Klar or Hoppa över. On a shared PC, every person who signs in can read the log Application. The answers belong to each person and stay in their own rows in History (Section 5).

**The source is registered once per PC.** Windows only accepts events from a source that it knows. Registering a new source needs admin rights, so it is done once by IT, at the same time as the files are copied to Program Files (Section 10), in a PowerShell window opened as administrator:

```powershell
New-EventLog -LogName Application -Source ActivityReminder
```

After that, the script of every person on the PC can write to it without admin rights.

### 11.3 Testing the Fix: The 13:00 Reminder in Event Viewer

After the new script was copied to Program Files, the task was started again. Elin's settings had one reminder that day, at 13:00. The pop-up came, and Elin clicked **Klar**.

**Finding the events.** In Event Viewer (`eventvwr.msc`), the reminder's events are found in three clicks (Figure 57):

1. **Windows Logs** > **Application**.
2. **Filter Current Log...** in the right pane.
3. Under **Event sources**, only **ActivityReminder**.

![The filter on the source ActivityReminder](Screenshots/eventviewer-filter-source.png)

*Figure 57. The log Application is filtered on the source ActivityReminder.*

**The events of the run.** The log Application holds more than 31,000 events of all programs. After the filter, only the reminder's events are left (Figure 58):

1. The filter: log Application, source ActivityReminder, 6 events.
2. The six events of the run, read from the bottom up: signed in as Elin (1000), her two movements (1001), the time 13:00 (1002), the reminder Handledscirklar at 13:00:42 (1003), the answer saved at 13:01:54 (1005), and no more reminders today (1013).
3. The text of event 1005: **Answer saved in History: Handledscirklar**, without the answer.

![The six events of the run at 13:00](Screenshots/eventviewer-activityreminder-events.png)

*Figure 58. Event Viewer shows each step of the run, with the time of each step.*

The times match Task Scheduler in [Figure 56](Screenshots/taskscheduler-history-run-1300.png): the task started at 13:00:36, the script signed in five seconds later, and the task ended at 13:01:54, at the same second as the last event.

**The same answer in Elin's week.** Elin then opened **Min vecka** in the app (Section 9) (Figure 59):

1. **Klar: 7**, two more than in [Figure 47](Screenshots/powerapps-myweek-elin.png): the answers at 12:30 (Section 10) and at 13:00.
2. The newest row: **lör 28 nov 13:00, Handledscirklar, Klar**. This is the answer that event 1005 reported as saved.

![Elin's week with the answer of 13:00](Screenshots/powerapps-myweek-elin-1300.png)

*Figure 59. The answer from the run at 13:00 is in Elin's week.*

IT can now see each step of the reminder in Event Viewer, and the answers stay private to each person. The expected results were reached.

The reminder now tells IT what it does: when it signed in, when the pop-up came and when the answer was saved, or why nothing happened. Elin sees her own answers in the app, and IT sees the steps in Event Viewer, without seeing the answers. This is the base for real troubleshooting: in Section 12, a small change on the site makes Elin's answers disappear without any error, and Event Viewer is the only place that shows why.

## 12. November 28: Elin's Answer Is Missing

Section 11 gave IT a place to see what the reminder does. The same afternoon, a small change on the site shows why this matters.

| | |
|---|---|
| Reported by | Elin Nyström |
| Symptom | "I clicked Klar at 13:30, but Min vecka does not show it." |
| Component | The reminder on the PC and the list History |
| Impact | Answers are not saved; the weekly numbers are wrong |

### 12.1 How It Started: Klar Was Clicked, but Nothing Was Saved

At 13:30 the pop-up came as usual, and Elin clicked **Klar**. A few minutes later she opened **Min vecka** in the app (Figure 60):

1. **Klar: 7**, the same number as after the reminder at 13:00 ([Figure 59](Screenshots/powerapps-myweek-elin-1300.png)).
2. The newest row is still **lör 28 nov 13:00**. The answer of 13:30 is not there.

![Min vecka without the answer of 13:30](Screenshots/powerapps-myweek-1330-missing.png)

*Figure 60. Elin's week does not show the answer she just gave.*

For Elin, this means:

- **Her work is not counted:** she did the break, but her week says she did not.
- **No message:** the pop-up closed normally, and the app opens without any error.

For the support team, this means:

- **Nothing looks wrong:** the app works, and the reminder came on time.
- **Task Scheduler is green:** the run that started at 13:20 ended at 13:33:45 with "The operation completed successfully" (Figure 61).

The Task Scheduler view of the run (Figure 61):

1. **ActivityReminder**, last run 13:20:06, last result "The operation completed successfully".
2. The events of the run: started at 13:20:06 (129, 100, 200, 110), and completed at 13:33:45 (201, 102), without any error.

![Task Scheduler says the run was successful](Screenshots/taskscheduler-history-run-1320-ok.png)

*Figure 61. Task Scheduler shows a successful run, even though the answer was not saved.*

### 12.2 Finding the Cause: The Warning in Event Viewer

The place to look is the one from Section 11: Event Viewer, the log Application, filtered on the source ActivityReminder ([Figure 57](Screenshots/eventviewer-filter-source.png)). Between the normal blue events, there is one yellow one (Figure 62):

1. **Warning 2002** at 13:33:45, the second when Elin clicked Klar.
2. Its text: **SharePoint not reachable, the answer waits in the queue: Response status code does not indicate success: NotFound (Not Found).**

![Warning 2002 in Event Viewer](Screenshots/eventviewer-warning-2002.png)

*Figure 62. The warning that tells why the answer was not saved.*

**How to read the warning.** The first words are the script's own guess: "SharePoint not reachable". The words after the colon come from SharePoint itself, and they say something more exact: **NotFound**. A PC without network gets no answer from SharePoint at all. Here SharePoint did answer, so the network works. It only says that the thing the script asked for does not exist. The script asked for one thing only: the list **History**, to add a row to it (Section 8):

```powershell
Invoke-MgGraphRequest -Method POST -Uri "$siteApi/lists/History/items" ...
```

**The list has a new name.** In the list settings of the site Friskvård, the list is now called **Historik** (Figure 63). Karin had renamed it earlier that day, so that all names on the site are in Swedish:

1. **Name: Historik**.
2. The web address still ends with **/Lists/History**. Renaming a list changes only the name that people see, not the address.
3. The new name in the menu of the site.

![The list History is now called Historik](Screenshots/sharepoint-list-renamed-historik.png)

*Figure 63. The list was renamed to Historik, but its web address stayed the same.*

**Why the app still works.** When the app was connected to the list in Section 6.1, Power Apps saved the list's ID, a long number that never changes. So the app still finds the list and shows the old rows. The script asks for the list by its name, and there is no list called History anymore.

**The answer is not lost.** As planned in Section 8, the answer was first written to a small file on the PC. The file is still there, in the person's own folder `%LOCALAPPDATA%\ActivityReminder\queue` (Figure 64):

1. The folder **queue**, with one file, named after the time it was written.
2. The answer: Handledscirklar, **Klar**, on DESKTOP-UH2J0N9. The times end with "Z", which means world time (UTC): 12:30Z is 13:30 in Sweden.

![The answer waits in the queue on the PC](Screenshots/explorer-queue-answer-waiting.png)

*Figure 64. The answer of 13:30 waits on the PC until it can be sent.*

In short: the list was renamed, the script could not find it, and only Event Viewer showed this.

### 12.3 Defining the Fix: The List Gets Its Name Back

The first idea of many people is to restart the PC or install the reminder again. Neither helps: the PC and the script are fine, the change is on the site. A second idea is to change the script to the new name Historik. This works, but then every PC needs a new version of the script, and the next rename breaks it again.

| Goal | Today | Expected after the fix |
|---|---|---|
| **Answers are saved** | Each answer waits in the queue (warning 2002) | Each answer is saved in History (event 1005) |
| **No answer is lost** | The answer of 13:30 is only on the PC | The answer of 13:30 is in History |
| **Elin's week is right** | Klar: 7, no row for 13:30 | Klar: 8, with the row for 13:30 |
| **Nothing else changes** | The app and the older answers work | The same |

In short, the list must be found by the script again, without a new version on any PC.

### 12.4 The Fix: Renaming the List Back

**Problem: the script and the list do not agree on the name.** The script looks for History; the list is called Historik. *Solution: the list is named History again.* This is the smallest change: one field on the site, and every PC works again at once. The list names are used by the reminder, so they must stay as they are.

In the list settings, under **List name, description and navigation** (Figure 65):

1. **Name: History**, then **Save**.

![The list gets its name History back](Screenshots/sharepoint-list-name-back-history.png)

*Figure 65. The list is named History again.*

### 12.5 Testing the Fix: The Answer Arrives

| Case | Before the fix | Expected after the fix |
|---|---|---|
| The answer of 13:30 | Waits in the queue on the PC | Saved in History at the next start |
| Event Viewer | Warning 2002 | Information 1005, Answer saved in History |
| Min vecka | Klar: 7, no row for 13:30 | Klar: 8, the row for 13:30 at the top |
| The older answers (12:30, 13:00) | In History | Unchanged |

Elin added one more reminder at 14:00 in the app, and the task was started with **Run** at 13:39. As described in Section 8, the script first sends any answers that are still waiting, and then waits for the next reminder. Event Viewer shows this right after the start (Figure 66):

1. **1005, Answer saved in History: Handledscirklar** at 13:39:46, one second after the sign-in (1000) and before the next reminder. This is the waiting answer of 13:30.
2. The warning **2002** from 13:33:45 is still in the log below it, so the whole case can be followed from top to bottom.
3. The text of event 1005.

![The waiting answer is saved after the fix](Screenshots/eventviewer-1005-after-fix.png)

*Figure 66. The answer from the queue is saved as soon as the script starts.*

The folder queue on the PC is now empty. Elin opened **Min vecka** again (Figure 67):

1. **Klar: 8**.
2. **lör 28 nov 13:30, Handledscirklar, Klar** is the newest row. The answers of 13:00 and 12:30 are unchanged below it.

![Min vecka with the answer of 13:30](Screenshots/powerapps-myweek-1330-back.png)

*Figure 67. The answer of 13:30 is in Elin's week.*

The answer was saved, nothing was lost, and Elin's week is right again. The expected results were reached.

A renamed list stopped all answers from being saved, while the app and Task Scheduler showed no problem at all. Event Viewer was the only place that showed the cause, and the fix was one field on the site. The answer that waited on the PC arrived by itself, so Elin did not lose a single break.

## 13. One Script: IT Sets Up a PC in One Step

Sections 10 and 11 set up the reminder on Elin's PC by hand. The hospital has many shared PCs, and each one needs the same setup.

### 13.1 The Question: How Does the Reminder Reach Every PC?

On Elin's PC, IT did four things by hand, as an admin:

1. Installed the module Microsoft.Graph.Authentication (Section 8).
2. Copied the three files to `C:\Program Files\ActivityReminder` (Section 10).
3. Made the task ActivityReminder, with settings on four tabs (Section 10.1).
4. Registered the source ActivityReminder in the Windows log (Section 11).

For the support team, this means:

- **The same clicks on every PC:** each step is repeated on each PC.
- **Easy to miss a setting:** one forgotten checkbox, for example the one for battery, and the reminder never starts on that laptop. Nothing tells IT about it.
- **The module was only for one person:** on Elin's PC, the module had been installed in the personal folder of the person who installed it (`Documents\WindowsPowerShell\Modules`). Another person who signs in to the same PC could not load it, so the script could not sign them in.

### 13.2 The Fix: One Install Script

*Solution: one PowerShell script that does all four things.* The script `Install-ActivityReminder.ps1` lies next to the three reminder files. IT opens PowerShell with **Run as administrator** and runs it once per PC. The script does the same four steps as by hand, and one more:

1. Installs the module for **all users**, in `C:\Program Files\WindowsPowerShell\Modules`, where every person on the PC can load it.
2. Copies the three files to `C:\Program Files\ActivityReminder`.
3. Registers the source ActivityReminder, if it is not there yet.
4. Makes the task ActivityReminder with the settings from Section 10.1: at sign-in, for the group Users, `conhost.exe --headless`, also on battery, never two at once.
5. Writes one event, **1020**, to the Windows log: "ActivityReminder 1.0 installed in C:\Program Files\ActivityReminder." IT can then see in Event Viewer when and which version was installed on the PC.

The same script has two more uses:

- **Update:** running it again copies the new files over the old ones and makes the task again. So a new version of the reminder reaches a PC in one step.
- **Remove:** with `-Uninstall`, it removes the task, the folder in Program Files and the event source. The answers in SharePoint and each person's own folder on the PC stay.

```powershell
.\Install-ActivityReminder.ps1              # install, or update to this version
.\Install-ActivityReminder.ps1 -Uninstall   # remove the reminder from the PC
```

The script only works in a PowerShell window opened as administrator. Otherwise, it says so and changes nothing. The install alone shows nobody anything: each person still turns the reminder on in the app (Section 6).

### 13.3 The First Run: "Installed", but the Module Is Missing

Elin's PC was the first one. So that it starts from the same state as a new PC, the setup made by hand was first removed with `-Uninstall`, and then the script was run to install everything again (Figure 68):

1. The task, the folder and the event source were removed.
2. A yellow **WARNING**: "The version '2.41.2' of module 'Microsoft.Graph.Authentication' is currently in use. Retry the operation after closing the applications."
3. Right after the warning, the script still wrote **Module Microsoft.Graph.Authentication: installed.**

![The first run: a warning, but the script says installed](Screenshots/powershell-install-module-in-use.png)

*Figure 68. The module was not installed, but the script went on as if it was.*

All the other steps worked: the files, the event source, the task and event 1020 were there. But the folder `C:\Program Files\WindowsPowerShell\Modules\Microsoft.Graph.Authentication` did not exist. The module was still only in the personal folder, so the main goal of the script was not reached, and the script did not tell.

**Why the script did not notice.** `Install-Module` treated "in use" as a warning, not as an error. The script only stops on errors, so it went on to the next line.

**Who was using the module.** A PowerShell process with the reminder script was still running on the PC. It had started at 12:38:18, at the run with **Run** in Section 10.3 ([Figure 55](Screenshots/taskscheduler-history-hidden-run.png)). At 12:47 the task was stopped with **End**, and Task Scheduler wrote "stopped instance ... as request by user". But **End** only closes the program that the task started, which is `conhost.exe`. The PowerShell process inside it kept running in the background, without any window, and kept the module open. `-Uninstall` stopped the task in the same way, so the process was still there at 14:00.

For the support team, this means:

- **A false "installed":** the script says that everything worked while one part is missing.
- **Stopping the task is not enough:** a reminder can keep running after **End**, until the person signs out.

### 13.4 The Second Fix: Stop Every Running Reminder, Then Check

**Problem 1: an old reminder keeps the module open.** *Solution: the script stops every running reminder first.* A new small function looks for each PowerShell process that runs `Start-ActivityReminder.ps1`, for every person on the PC, and ends it. It runs before the module is installed, and also at `-Uninstall`:

```powershell
function Stop-Reminder {
    # Stopping the task ends only conhost.exe. The PowerShell window inside it can keep running,
    # so every running copy of the reminder, for every person on the PC, is ended here.
    if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
        Stop-ScheduledTask -TaskName $taskName
    }
    $running = Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" |
        Where-Object { $_.CommandLine -like '*Start-ActivityReminder.ps1*' }
    foreach ($process in $running) {
        Stop-Process -Id $process.ProcessId -Force
    }
    if ($running) { Write-Step "Running reminders stopped: $(@($running).Count)." }
}
```

- `Get-CimInstance Win32_Process`: lists the programs running on the PC, with the full command that started each one.
- `CommandLine -like '*Start-ActivityReminder.ps1*'`: keeps only the PowerShell processes of the reminder, not other PowerShell windows.
- `Stop-Process`: ends the process. The reminder starts again at the next sign-in.

**Problem 2: the script believes a warning.** *Solution: the script checks the result itself.* After `Install-Module`, the script looks for the module folder in Program Files. If it is not there, the script stops with a clear message, before anything else is changed:

```powershell
Install-Module -Name Microsoft.Graph.Authentication -Scope AllUsers -Force
# Install-Module can end with only a warning, so the folder is checked before going on.
if (-not (Test-Path $moduleFolder)) {
    Write-Step 'Module Microsoft.Graph.Authentication could not be installed. Nothing else was changed.'
    exit 1
}
```

### 13.5 Testing the Fix: The Module Is Installed for Everybody

| Case | Before the fix | Expected after the fix |
|---|---|---|
| The reminder from 12:38 | Still running, keeps the module open | Stopped by the script |
| The module | Only in the personal folder | In Program Files, for all users |
| The script's message | "installed", although it was not | "installed" only when it is |
| Files, event source, task, event 1020 | Done | The same |

The script was run once more in the same window (Figure 69):

1. **Running reminders stopped: 1.** This is the process from 12:38.
2. **Module Microsoft.Graph.Authentication: installed.**, this time without a warning. The folder is now in `C:\Program Files\WindowsPowerShell\Modules`.
3. **ActivityReminder 1.0 is installed. It starts at the next sign-in.**

![The second run: the old reminder is stopped and the module is installed](Screenshots/powershell-install-ok.png)

*Figure 69. The script stops the old reminder first, and the module is installed for all users.*

The event source was already there from the first run, so it was left as it was.

**The install in Event Viewer.** With the same filter as in Section 11.3, the newest event is the one from the install (Figure 70):

1. **1020** at 14:03:22, from the second run. The 1020 from the first run (14:00:23) is below it.
2. Its text: **ActivityReminder 1.0 installed in C:\Program Files\ActivityReminder.**

![Event 1020 in Event Viewer](Screenshots/eventviewer-1020-installed.png)

*Figure 70. Event Viewer shows when and which version was installed on the PC.*

**The task made by the script.** In Task Scheduler, the task looks the same as the one made by hand in Section 10.1 (Figure 71):

1. **ActivityReminder**, **Ready**, **At log on of any user**. It has not run yet: it waits for the next sign-in.
2. The tab **Actions**.
3. The action, the same as in [Figure 51](Screenshots/taskscheduler-action-conhost.png): `conhost.exe --headless powershell.exe ... -File "C:\Program Files\ActivityReminder\Start-ActivityReminder.ps1"`.

![The task after the install](Screenshots/taskscheduler-after-install.png)

*Figure 71. The script made the same task as the one made by hand.*

The files in Program Files are the same as the ones next to the script, and no reminder is left running. The expected results were reached.

IT now sets up a PC with one script instead of four steps by hand, and the same script updates or removes the reminder. Every person who signs in to the PC can use the reminder, and the script now tells the truth when a step does not work.

## 14. The Weekly Summary: Karin Sees the Use per Department

With the install script from Section 13, the reminder now reaches every PC. Karin also asked to see whether the app is used, but only as counts per department, without names (Section 2.2). This section builds the flow that makes this count every Monday.

### 14.1 The Question: How Many Breaks Were Taken Last Week?

During week 48 (23 to 29 November), three more people started to use the app: Linnea Bergström at Akutmottagningen, Mikael Lindgren at Röntgenkliniken and Amira Haddad at HR-enheten. IT added them to the group "Rörelsepaus - användare" (Section 5.1), so six people in three departments now answer the reminders. At the end of the week, the list History held 59 answers.

Karin cannot simply open History and count. As a site owner she could see every row, but each row carries the name of the person who answered, and the summary must not show names (Section 5). Counting 59 rows by hand every week would also take time, and the number of rows grows with every new user.

For Karin, this means:

- **No overview:** she cannot see if the app is used, or in which department.
- **Names in the way:** the only place with the numbers also shows who skipped which break.

The goal is a short list with one row per department and week: how many breaks were done, how many were skipped, and how many people answered. A flow in Power Automate fills it by itself every Monday morning, so the numbers are ready when Karin starts her week.

### 14.2 How the Access Works: One List, Different Views

Before the setup, one question needs a clear answer, because it is easy to get wrong: if each person may only see their own answers, how can a flow count the answers of a whole department?

**There is only one History.** Elin does not have her own SharePoint, and neither does Jonas. All answers from all staff go into the same list, History, on the Friskvård site (Section 4.3). Each row carries the name of the person who created it in the automatic column Created By. One real row from week 48 looks like this:

| Movement | ReminderTime | Answer | Created By |
|---|---|---|---|
| Nackrullning | 24 Nov 10:18 | Klar | Elin Nyström |

At the end of week 48, the list held 59 such rows: Elin 12, Linnea 6, Jonas 8, Mikael 9, Sanna 14 and Amira 10.

**The same list looks different to each person.** History has the setting "Read access: only their own" (Section 5.3). So what someone sees depends on who opens the list:

| Who opens History | What they see | Why |
|---|---|---|
| **Elin** (staff) | Her own 12 rows | The setting hides the other 47 rows from her |
| **Jonas** (staff) | His own 8 rows | The same setting. He never sees Elin's rows |
| **Karin and IT** (site owners) | All 59 rows, with names | Site owners are not limited by the setting |
| **Friskvård Rapport** (service account) | All 59 rows, with names, read only | It has the permission level Read All Items (Section 14.3) |

The service account is the only one besides the owners that sees all rows. Its permission works like a key that opens every drawer of one cabinet, but only to look: it cannot change or delete a row, and it opens no other list on the site except Weekly Summary.

**The department comes from the person, not from History.** History has no column for the department. For each person, the flow asks Microsoft 365 which department that person belongs to, the same information everyone in the hospital already sees in the Outlook address book. For Elin, the answer is Akutmottagningen.

**Names go in, only counts come out.** The flow uses the names only to find the department, and writes one row per department with counts:

| The flow reads (with names) | | The flow writes (no names) |
|---|---|---|
| Elin: 12 answers, 8 Klar | Akutmottagningen | **Akutmottagningen**: Done 11, Skipped 7, 2 people |
| Linnea: 6 answers, 3 Klar | Akutmottagningen | |
| Jonas: 8 answers, 6 Klar | Röntgenkliniken | **Röntgenkliniken**: Done 12, Skipped 5, 2 people |
| Mikael: 9 answers, 6 Klar | Röntgenkliniken | |
| Sanna: 14 answers, 11 Klar | HR-enheten | **HR-enheten**: Done 20, Skipped 4, 2 people |
| Amira: 10 answers, 9 Klar | HR-enheten | |

**Who can open the summary.** The list Weekly Summary is Karin's report. Karin and IT can read it, and the service account can add the rows of each week. Elin, Jonas and the rest of the staff have no access to it at all.

Figure 72 shows the whole picture: the one list History on the left, who opens it in the middle, and the summary without names on the right.

![Who sees which answers in History, and what reaches Weekly Summary](Screenshots/sharepoint-who-sees-which-answers.png)

*Figure 72. One list, different views: staff see their own rows, the service account reads all rows, and only counts reach the summary.*

In short, nobody on the staff gets to see more than before. Only the service account reads all answers, it cannot change them, and what it writes holds no names.

### 14.3 The Setup: A Service Account and the List "Weekly Summary"

**A service account, not a person.** A flow runs with the account of its owner. If the flow belonged to Karin or to someone in IT, it would stop when that person changes job, and it would have all the rights of that person. So IT created a separate account only for this flow: **Friskvård Rapport** (`rapport.friskvard@...`), in the department Företagshälsan. It has a Microsoft 365 licence, so it can run flows, but no admin rights. The flow is built and owned by this account.

**The list "Weekly Summary".** A new list on the Friskvård site holds the result, one row per department and week:

- **Week** (text) is the week label, for example `2026-W48`.
- **WeekStart** (date) is the Monday of that week.
- **Department** (text) is the name of the department.
- **Done**, **Skipped** and **ActiveUsers** (numbers) are the counts.

**Who may do what.** The service account needs to read every answer in History, but the list only lets each person see their own rows (Section 5.3). A normal Read permission would therefore show the account only its own rows, which are none. IT gave the account a permission level called **Read All Items**: Read plus "Override List Behaviors", the right that lets someone see all rows, as site owners do. It can read, but not change anything.

| Who | Where | Permission | Why |
|---|---|---|---|
| Friskvård Rapport (service account) | History | Read All Items (Read + Override List Behaviors) | Reads every answer, changes nothing |
| Friskvård Rapport (service account) | Weekly Summary | Contribute | Adds the rows of each week |
| Site owners (Karin and IT) | Weekly Summary | Full Control | Karin reads the summary |
| The staff group | Weekly Summary | No access | The summary is for Karin only |
| Friskvård Rapport (service account) | Connection: SharePoint | Its own sign-in | Reads History and writes Weekly Summary |
| Friskvård Rapport (service account) | Connection: Office 365 Users | Its own sign-in | Looks up the department of each person |

A connection is the saved sign-in that a flow uses to reach a service. Both connections were created by the service account itself.

### 14.4 The Flow, Part 1: The Week and the Answers

The flow is a **scheduled cloud flow** named "Veckosammanställning rörelsepaus" (Swedish for "weekly summary movement break"). It was built in the Power Automate designer, signed in as Friskvård Rapport. Each action got a short English name, because the formulas later refer to the actions by these names.

**The schedule.** The first part of the flow is the trigger, the part that decides when the flow starts. The trigger **Recurrence** is set to every Monday at 06:00, Swedish time. The numbers in Figure 73 match the settings:

1. **Interval** 1 and **Frequency** Week: once a week.
2. **Time zone** (UTC+01:00) ... Stockholm ..., so 06:00 means 06:00 in Sweden, also in summer time.
3. **On these days**: Monday.
4. **At these hours** 6 and **At these minutes** 0.
5. The preview confirms the setting: "Runs at 6:00 on Monday every week".

![The trigger: every Monday at 06:00](Screenshots/powerautomate-summary-trigger.png)

*Figure 73. The flow starts every Monday at 06:00, Swedish time.*

**Finding last week.** On Monday morning, the flow must count the week that just ended. Four **Compose** actions work this out. A Compose action holds one value, often the result of a formula, that later actions can use. Figure 74 shows one of them, **Week start**:

1. The formula in **Inputs**.
2. The action **Week start** in the flow, after **Recurrence** and **Today in Sweden**.

![The Compose action Week start with its formula](Screenshots/powerautomate-summary-week-start.png)

*Figure 74. The action "Week start" finds the Monday of last week.*

The four actions and their formulas:

- **Today in Sweden** is today's date in Swedish time. Power Automate works in UTC (world time), which is one or two hours behind Sweden.

  ```
  convertFromUtc(utcNow(), 'W. Europe Standard Time', 'yyyy-MM-dd')
  ```

- **Week start** is the Monday of last week. `dayOfWeek` gives 0 for Sunday, 1 for Monday and so on. `mod(add(..., 6), 7)` turns this into "days since Monday" (0 on Monday, 6 on Sunday). Going back that many days, and 7 more, lands on last week's Monday.

  ```
  formatDateTime(addDays(outputs('Today_in_Sweden'), sub(-7, mod(add(dayOfWeek(outputs('Today_in_Sweden')), 6), 7))), 'yyyy-MM-dd')
  ```

- **Next Monday** is the Monday after it, 7 days later. The week runs from Week start up to, but not including, Next Monday.

  ```
  formatDateTime(addDays(outputs('Week_start'), 7), 'yyyy-MM-dd')
  ```

- **Week label** is the Swedish week number, for example `2026-W48`. In Sweden, a week belongs to the year of its Thursday, and week 1 is the week with the first Thursday of the year. So the formula looks at the Thursday (Week start + 3 days), takes its day of the year, and counts in steps of 7.

  ```
  concat(formatDateTime(addDays(outputs('Week_start'), 3), 'yyyy'), '-W', formatNumber(add(div(sub(dayOfYear(addDays(outputs('Week_start'), 3)), 1), 7), 1), '00'))
  ```

**A place to collect the answers.** The action **Initialize variable** creates an empty list called AllAnswers. A variable is a value that the flow can change while it runs. The flow fills it later with one entry per answer (Figure 75):

1. **Name**: AllAnswers.
2. **Type**: Array, which means a list of values.
3. **Value**: `[]`, an empty list.
4. The action in the flow, after the four Compose actions.

![The variable AllAnswers](Screenshots/powerautomate-summary-variable.png)

*Figure 75. The empty list AllAnswers.*

**Try: the steps that may fail.** All the following steps sit inside a **Scope** named **Try**. A scope is a box that groups actions. If anything inside it fails, a second scope, **Catch**, ends the run with a clear message (Section 14.5).

**The same week never twice.** If the flow is started again for a week that is already saved, the department rows would appear twice and Karin's numbers would double. So the first action in Try, **Saved rows of the week** (SharePoint **Get items**), looks in Weekly Summary for rows of this week. Get items reads the rows of a list, and the **Filter Query** tells SharePoint which rows to send (Figure 76):

1. **List Name**: Weekly Summary.
2. The filter: only rows whose Week (the column Title inside SharePoint) is the week label.

![Get items on Weekly Summary with a filter on the week](Screenshots/powerautomate-summary-saved-rows.png)

*Figure 76. The flow looks for rows that are already saved for this week.*

```
concat('Title eq ''', outputs('Week_label'), '''')
```

This builds the text `Title eq '2026-W48'`. The two quote signs `''` inside a text stand for one quote sign.

The condition **Week already saved** checks whether any row came back (Figure 77):

1. The condition: `length(body('Saved_rows_of_the_week')?['value'])` is greater than `0`. `length` counts the rows.
2. If it is true, the action **Terminate** stops the flow.
3. **Status** Cancelled: the run ends as "cancelled", not as an error, because nothing is wrong.

![The condition Week already saved with Terminate](Screenshots/powerautomate-summary-week-already-saved.png)

*Figure 77. If the week is already saved, the flow stops without changing anything.*

**The answers of the week.** The action **Answers of the week** (SharePoint **Get items**) reads History, but only the rows of that week (Figure 78):

1. **Site Address**: the Friskvård site.
2. **List Name**: History.
3. The filter on the column ReminderTime, from Week start up to Next Monday.

![Get items on History with a filter on the week](Screenshots/powerautomate-summary-history-filter.png)

*Figure 78. The flow reads only the answers of last week.*

```
concat('ReminderTime ge ''', convertToUtc(outputs('Week_start'), 'W. Europe Standard Time'), ''' and ReminderTime lt ''', convertToUtc(outputs('Next_Monday'), 'W. Europe Standard Time'), '''')
```

`ge` means "greater than or equal" and `lt` means "less than". SharePoint saves times in UTC, so both dates are turned from Swedish time into UTC first. Without this, answers from late Sunday evening or early Monday morning would end up in the wrong week.

Get items sends at most 100 rows by default. When more staff use the app, a week can hold many more answers. On the tab **Settings** of the same action (Figure 79):

1. The tab **Settings**.
2. **Pagination** On with **Threshold** 5000: the flow keeps asking SharePoint for the next rows, up to 5000.
3. The action **Answers of the week**, inside Try, after the condition.

![Pagination on with a threshold of 5000](Screenshots/powerautomate-summary-pagination.png)

*Figure 79. Pagination makes the flow read all answers of the week, not only the first 100.*

### 14.5 The Flow, Part 2: From Answers to Departments

The rest of the flow turns the list of answers into one row per department. History has no column for the department, because the department belongs to the person, not to the answer. The department is kept on the person's account in Microsoft 365, so the flow looks it up there.

**Each person once.** The action **Emails** (**Select**) takes the email address of the person who created each answer. Select turns each row of a list into a new value. The action **People** (Compose) then removes the doubles. `union` joins two lists and keeps each value only once, so joining the list with itself gives each person once:

```
item()?['Author']?['Email']                 (Emails, from body('Answers_of_the_week')?['value'])
union(body('Emails'), body('Emails'))       (People)
```

The run of week 48 (Section 14.6) shows what these two actions produce (Figure 80):

1. **Emails**: one address per answer, so Elin's address appears once for each of her 12 answers.
2. **People**: each address only once. The six people of the week are left.

![The run: Emails and People](Screenshots/powerautomate-summary-run-people.png)

*Figure 80. From 59 answers to six people.*

**For each person.** An **Apply to each** loop named **For each person** goes through People. A loop repeats the same actions for each value in a list. Under **Settings**, **Concurrency control** is set to 1, so the loop handles one person at a time. Otherwise, two rounds could change the variable AllAnswers at the same moment and one of them would be lost. Inside the loop:

1. **Profile** (Office 365 Users **Get user profile (V2)**) reads the person's account, with the email address as **User** (`items('For_each_person')`).
2. **Answers of the person** (**Filter array**) keeps only the answers of this person: `item()?['Author']?['Email']` is equal to `items('For_each_person')`.
3. **Answers with department** (**Select**) writes each answer again, now with the department:

   | Key | Value |
   |---|---|
   | ID | `item()?['ID']` |
   | Person | `items('For_each_person')` |
   | Department | `if(empty(body('Profile')?['department']), 'Okänd avdelning', body('Profile')?['department'])` |
   | Answer | `item()?['Answer']?['Value']` |

   If a person has no department on their account, the answer is counted under "Okänd avdelning" (unknown department) instead of being lost.
4. **All answers so far** (Compose) adds these answers to the ones collected before: `union(variables('AllAnswers'), body('Answers_with_department'))`. The ID keeps two equal answers apart, so `union` removes none of them.
5. **Set variable** saves the result in AllAnswers: `outputs('All_answers_so_far')`.

In the same run, the loop shows one round at a time (Figure 81):

1. **Show 1 of 6**: the loop ran six times, once per person. The arrows show the other rounds.
2. The output of **Answers with department** in the first round: Elin's first answer, now with **Department** "Akutmottagningen" and **Answer** "Klar".

![The run: For each person, the first of six rounds](Screenshots/powerautomate-summary-run-each-person.png)

*Figure 81. Each answer gets the department of the person who gave it.*

The person's name and email address stay inside the flow. Nothing of them is written to the summary.

**For each department.** The action **Departments** (Select, `item()?['Department']`) lists the department of every answer, and a second loop, **For each department**, goes through them once each: `union(body('Departments'), body('Departments'))`. Inside it:

1. **Answers of the department** (Filter array): `item()?['Department']` is equal to `items('For_each_department')`.
2. **Done answers** (Filter array): from these, the ones where `item()?['Answer']` is equal to `Klar`.
3. **People of the department** (Select): the person of each answer, `item()?['Person']`.
4. **Save the department** (SharePoint **Create item**) adds one row to Weekly Summary:

   | Column | Value |
   |---|---|
   | Week | `outputs('Week_label')` |
   | WeekStart | `outputs('Week_start')` |
   | Department | `items('For_each_department')` |
   | Done | `length(body('Done_answers'))` |
   | Skipped | `sub(length(body('Answers_of_the_department')), length(body('Done_answers')))` |
   | ActiveUsers | `length(union(body('People_of_the_department'), body('People_of_the_department')))` |

   Skipped is all answers minus the done ones. ActiveUsers counts each person of the department once.

In the run, this loop also shows its rounds (Figure 82):

1. **Show 1 of 3**: one round per department.
2. The output of **Save the department** in the first round: the new row in Weekly Summary, with **Title** (the column Week) "2026-W48", **Department** "Akutmottagningen" and **Done** 11.

![The run: For each department, the saved row](Screenshots/powerautomate-summary-run-each-department.png)

*Figure 82. One row is saved for each of the three departments.*

**Catch: a clear message when something fails.** The scope **Catch** comes after Try. Under **Settings > Run after**, it runs only when Try **has failed** or **has timed out**, not when Try succeeds. Inside it, the action **Terminate failed** ends the run with the status Failed, the code `SummaryFailed` and the message:

```
Veckosammanställningen för @{outputs('Week_label')} kunde inte sparas.
```

("The weekly summary for 2026-W48 could not be saved.") Without Catch, a failed run would only show the error of the action that failed, and the run history would not tell at once which week is missing.

### 14.6 The Final Result: Week 48 in the List

After the first full week with six users, the flow was started by hand with **Run** on Sunday 29 November. The road map below shows what was expected:

| Department | Answers in History | Expected Done | Expected Skipped | Expected ActiveUsers |
|---|---|---|---|---|
| Akutmottagningen (Elin, Linnea) | 18 | 11 | 7 | 2 |
| Röntgenkliniken (Jonas, Mikael) | 17 | 12 | 5 | 2 |
| HR-enheten (Sanna, Amira) | 24 | 20 | 4 | 2 |

The expected numbers come from History, person by person: Elin 12 answers (8 Klar), Linnea 6 (3), Jonas 8 (6), Mikael 9 (6), Sanna 14 (11) and Amira 10 (9).

**The flow and its runs.** The page of the flow shows how it is set up and how it ran (Figure 83):

1. **Primary owner**: Friskvård Rapport, the service account.
2. **Status**: On.
3. The connection to SharePoint, signed in as the service account.
4. The run history: two runs on 29 November, both **Succeeded**. The run at 08:52 counted week 47, the week before the six users started. History had no answers for that week, so nothing was saved. The run at 08:58 counted week 48.

![The flow page with the owner and the run history](Screenshots/powerautomate-summary-flow-page.png)

*Figure 83. The flow is owned by the service account and both runs succeeded.*

**Inside the run of week 48.** Opening the run at 08:58 shows each action with a green check mark and its values (Figure 84):

1. The run: "Ran at 11/29/2026 8:58:05 AM" and "Your flow ran successfully".
2. **Week start**: `2026-11-23`, the Monday of week 48.
3. **Week label**: `2026-W48`.

![The run of week 48: week start and week label](Screenshots/powerautomate-summary-run-week.png)

*Figure 84. The flow found the right week.*

Further down in the same run (Figure 85):

1. The same run.
2. **Try** with all its actions green. **Saved rows of the week** found no rows, so the flow went on. **Answers of the week** read the 59 answers, and **People** held the six people.
3. **Catch**: **Skipped**, because nothing failed.

![The run of week 48: Try succeeded and Catch was skipped](Screenshots/powerautomate-summary-run-try.png)

*Figure 85. All steps in Try succeeded, so Catch did not run.*

**The list.** Weekly Summary now holds three rows, created by Friskvård Rapport (Figure 86):

1. **Week**: 2026-W48 on all three rows.
2. **Department**: Akutmottagningen, HR-enheten and Röntgenkliniken.
3. **Done** and **Skipped**: 11 and 7, 20 and 4, 12 and 5.
4. **ActiveUsers**: 2 in each department.

![Weekly Summary with the three rows of week 48](Screenshots/sharepoint-weekly-summary-week48.png)

*Figure 86. The summary of week 48, one row per department and no names.*

All numbers match the road map. The expected results were reached.

Karin now gets the use of the app per department every Monday morning, without opening History and without seeing any names. The flow runs with its own service account, which can read the answers but not change them, and the same week is never saved twice.
