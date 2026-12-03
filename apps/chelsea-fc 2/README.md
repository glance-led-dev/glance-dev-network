# Chelsea FC for Glance LED

A 64 × 32 fan app for Chelsea's men's first team. It follows the three-screen rotation in chris-smith's Arsenal FC app. Scores always put Chelsea first, including away matches. The panel requests fresh scores, fixtures, results and standings every five minutes. A goal appears on the first refresh for which the score feed reports it. [Original Glance app](https://github.com/glance-led-dev/glance-dev-network/tree/main/apps/arsenal-fc)

| Screen | What the panel shows |
| --- | --- |
| Match | During play, the score, opponent and reported minute or half-time. Between matches, the next opponent, day, kickoff time and home, away or neutral venue. A star marks a European club competition. |
| Result | The latest completed match, date and a Chelsea win, draw or loss. For a shootout the panel shows the match score, the outcome of the shootout and a PEN or PK label. |
| Table | Chelsea's Premier League position, points and goal difference. When recent league results are available, the last five appear along the bottom, newest on the right. W, D and L identify each result. |

## Preview and submit from a Mac

The ZIP contains the completed app. Glance Dev Studio can validate the three screens, generate official previews and open the GitHub pull request. [Glance contribution guide](https://github.com/glance-led-dev/glance-dev-network/blob/main/CONTRIBUTING.md)

1. Double-click the ZIP in Finder. The extracted `chelsea-fc` folder contains `app.star`, `manifest.yaml`, `assets` and `preview`.
2. For a first-time installation, open Terminal on your Mac. With Git and Python 3.9 or newer installed, run the commands below. They put Glance in your Documents folder and open its `apps` folder in Finder. If you already have a working Glance checkout, open its `apps` folder and continue at step 3. [Glance installation guide](https://glance-led.dev/docs/getting-started/install/)

   ```sh
   cd ~/Documents
   git clone https://github.com/glance-led-dev/glance-dev-network.git
   cd glance-dev-network
   python3 -m venv .venv
   source .venv/bin/activate
   python -m pip install -e .
   open apps
   ```

3. Copy the extracted `chelsea-fc` folder into `apps`. The manifest should now be at `apps/chelsea-fc/manifest.yaml`. Version 1.0.1 sets `refresh: 300`.
4. Sign in to GitHub once before submitting. In Terminal, run `gh auth login` and choose GitHub.com, HTTPS, and browser authentication. If prompted to authenticate Git, choose **Yes**. If you need the GitHub CLI, install it from its website or use `brew install gh` if you use Homebrew. [GitHub CLI](https://cli.github.com/) · [Glance publishing guide](https://glance-led.dev/docs/publish/submit/)
5. From the repository folder, with the virtual environment active, launch Studio.

   ```sh
   gdn studio apps/chelsea-fc
   ```

6. Preview **Match**, **Result** and **Table**. You can leave the football-data.org key blank. Click **Validate & Submit**, review the confirmation, tick the box and click **Publish**. Studio renders the official preview images, pushes the app to your GitHub fork and opens the pull request. If GitHub displays a form to finish the request, click **Create pull request**. You can run `gdn validate apps/chelsea-fc` for a local check or `gdn submit apps/chelsea-fc` for the same submission flow from Terminal. [Submit your app](https://glance-led.dev/docs/publish/submit/)
7. GitHub runs Glance's validator. After the Glance team reviews and merges the request, the app goes live in the catalog. Open **Community Apps** in Glance Setup and search for **Chelsea FC**. [Contribution guide](https://github.com/glance-led-dev/glance-dev-network/blob/main/CONTRIBUTING.md)

On Windows, `studio.bat` launches the same Studio interface from the repository folder. On macOS you can also use `studio.command`. [Studio guide](https://glance-led.dev/docs/studio/)

### Upload through GitHub in a browser

If you want to use GitHub's web interface, the ZIP also includes the app assets and three sample page previews. Studio can regenerate the preview images using the installed Glance fonts.

1. Sign in to GitHub, open the Glance repository, and click **Fork** and **Create fork**. Open the **apps** folder in your fork. [Glance repository](https://github.com/glance-led-dev/glance-dev-network) · [Fork a repository](https://docs.github.com/en/pull-requests/how-tos/work-with-forks/fork-a-repo)
2. Click **Add file → Upload files**. Drag the entire extracted `chelsea-fc` folder from Finder into the upload area. Enter `Add Chelsea FC Glance app` as the commit message. Choose the new branch option, name it `add-chelsea-fc` and click **Propose changes**. [GitHub upload instructions](https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository)
3. Open **Pull requests → New pull request** in the original Glance repository and select **compare across forks**. Use `glance-led-dev/glance-dev-network` and `main` as the base, and your fork and `add-chelsea-fc` as the head. Check that the files are under `apps/chelsea-fc/`, then click **Create pull request**. GitHub runs Glance's validator on the submission. [Create a pull request from a fork](https://docs.github.com/en/pull-requests/how-tos/create-pull-requests/creating-a-pull-request-from-a-fork)

## Settings and data

**Kickoff time zone.** The default is US Mountain (Denver). UK, US Eastern, US Central, US Pacific and Central Europe are also available. The app converts UTC kickoff times using the daylight saving rules for the selected zone. TODAY and TMRW use the same local calendar. A fixture without a confirmed time shows TIME TBD.

**Match data.** ESPN supplies Chelsea's all-competition fixtures and results, the competition scoreboard and the full Premier League table. The default setup requires no API key. A delayed score or feed outage produces a status message. If the main table is unavailable, the app checks TheSportsDB. When that backup returns just its first five rows and omits Chelsea, the panel identifies the limited coverage. [Chelsea fixtures](https://www.espn.com/soccer/team/fixtures/_/id/363/chelsea) · [Premier League table feed](https://site.api.espn.com/apis/v2/sports/soccer/eng.1/standings) · [TheSportsDB Chelsea profile](https://www.thesportsdb.com/team/133610-chelsea)

**Optional football-data.org key.** Paste your key in the dedicated API-key field in Studio or Glance Setup. The Result screen then checks football-data.org's finished matches from the past ten days as well. It displays the newest result available across the two feeds. Cup coverage can differ. [Register for a key](https://www.football-data.org/client/register)

## Artwork and previews

The blue CFC monogram is original 20 × 9 pixel lettering made for this app. The app uses Glance's built-in bitmap fonts. The included previews illustrate the December 3, 2026 snapshot with local bitmap lettering. Studio renders the installed panel fonts and fetches fresh data. Chelsea's December 5 home kickoff against Liverpool was scheduled for 12:30 p.m. in London, or 5:30 a.m. in Denver. Chelsea beat Crystal Palace 2–1 on December 2. [Chelsea fixture announcement](https://www.chelseafc.com/en/news/article/four-chelsea-december-fixtures-moved-for-tv) · [Chelsea match report](https://www.chelseafc.com/en/news/article/match-report-chelsea-2-1-crystal-palace-dec-26)
