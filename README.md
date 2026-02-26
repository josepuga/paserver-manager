# <img src="doc/paservermanager.png" alt="logo" style="width:80px;"/> PAServer Manager

Linux graphical manager for the **Embarcadero-Delphi PAServer** utility that allows compiling and running applications from Delphi on Windows to Linux.

- Allows managing different versions of PAServer comfortably with a couple of clicks.
- These versions are saved in **independent profiles**.
- Application in **AppImage format**, compatible with any of the most popular distros.

## Installation

- Download the AppImage from [Releases](https://github.com/josepuga/paserver-manager/releases)
- Depending on the distro, it is possible to run it by clicking from the file browser. However, the console method never fails.
  - Give it executable permissions:

```bash
chmod +x PAServer_Manager-x86_64.AppImage
```

- From now on, we can run the program from the console with:

```bash
./PAServer_Manager-x86_64.AppImage
```

## Configuration. Linux Part

- Select the profile or version that corresponds to the Delphi version being used and press `install version...`

  <img src="doc/paserver-1-select-version.png" alt="" style="width:500px;"/>

- Optionally, we can select a destination directory or leave the default one.
- Press `install` and in a few seconds PAServer will be installed from the official Embarcadero repositories and we will return to the main screen.

  <img src="doc/paserver-2-install-version.png" alt="" style="width:500px;"/>

  <img src="doc/paserver-3-install-success.png" alt="" style="width:500px;"/>

## Usage. Linux Part

From now on, each time we launch the application, we select the profile, click the top left `PLAY` button and we will see the message `Status: running @ IP_of_the_machine`. `STOP` (square) to stop it.

- We can select a listening Port and a password.

<img src="doc/paserver-4-running.png" alt="" style="width:500px;"/>

## Configuration. Windows Part

It is assumed that Delphi is already configured to have a **target platform** of Linux. That part is outside this mini-guide.

- In our project, we have to select `Linux 64-bit` at the top.
- We run the project (with or without debug, it doesn't matter).

  <img src="doc/delphi-design.png" alt="" style="width:500px;"/>

- The first time, a wizard will appear to create a connection profile with the Linux machine. We give it a name.

    <img src="doc/delphi-create-profile-1.png" alt="" style="width:500px;"/>

- Another window will ask for the IP of the Linux running PAServer. It is the IP that appears in `PAServer Manager` with status `Running @ ...`.
- If you don't modify the port, leave the default value. The same for the password.
- Make sure that `PAServer Manager` is running and click `Test Connection` to check that they communicate.

    <img src="doc/delphi-create-profile-2.png" alt="" style="width:500px;"/>

The first time the download process will take a long time. Click `Yes to All` if a confirmation window appears saying it will overwrite some file.

## Usage. Windows Part.

There is nothing else to do, as long as we have the Linux target platform selected, the run/debug process will be automatic.

Here is an example of the program running on Ubuntu.

<img src="doc/ubuntu-show-form.png" alt="" style="width:500px;"/>

## Errors and limitations

- Delphi 10.x versions and some 11.x are not available: This is because these versions use a different system to download PAServer and it would require me to modify quite a bit of code.
- It has not been tested extensively. The tests I have performed have been successful, but I cannot guarantee good results for other projects and other Delphi versions.
