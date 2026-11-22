# Data dictionary

The data comes from the [transfermarkt-datasets](https://github.com/dcaribou/transfermarkt-datasets) project and was downloaded on 20 November 2026. 

Each row is a player. There are 50,149 rows and no player appears twice, so we do not have to worry about the same footballer being counted more than once.

## Columns
The table has 26 columns although the only ones we will use are below: 

| Variable name | Readable name | Units | Definition |
|---|---|---|---|
| `player_id` | Player ID | none | Unique player identifier |
| `name` | Name | none | Player's full name |
| `height_in_cm` | Height | centimetres (cm) | Standing height |
| `date_of_birth` | Date of birth | date | Birthday in YYYY-MM-DD HH:MM:SS format |
| `country_of_citizenship` | Citizenship | none | The country whose citizenship a player holds. |
| `position` | Position | none | The broad role a player plays on the pitch. |
| `sub_position` | Specific position | none | The specific role within a broad position, e.g. centre-back. |
| `last_season` | Last season | season (start year) | The most recent season in which a player appears in the data. |

The other columns (club details, market value, contract dates, image links and so on) are not needed for our question.

## Data quality and cleaning notes
The raw file needs some cleaning before it can be used. 4,365 players in the whole file have no height recorded, and some recorded heights are clearly errors, since the smallest is 17 cm, so we remove heights outside a plausible range. Also, 586 players have position "Missing", and we cannot use them when comparing positions. We must also filter for people from England, Scotland, Wales and Northern Ireland.

## Cleaing Steps
The first step to clean the data is to keep British citizens only, which leaves 3,115 players. The reference mean and standard deviation come from UK data, so comparing them with players of other nationalities would be incorrect. Filtering on citizenship rather than the club's country means we disregard players who were signed by British clubs but are not British.

The second step is to keep currently active players, those whose `last_season` is 2025, which leaves 824 players. Heights and ages describe a player at one point in time. Including retired players would mix several generations, and their ages calculated from today's date would be meaningless.

The third step is to remove players with no recorded height, which leaves 699 players. We assume heights are missing at random, but this may not hold as lesser-known players may be less likely to have a height listed. This is an assumption to state in the report.

The fourth step is to remove impossible heights, those outside [TBD] to [TBD] cm. A value such as 17 cm is a data entry error, not a short footballer. 