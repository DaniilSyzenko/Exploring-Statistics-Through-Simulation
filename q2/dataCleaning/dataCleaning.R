# read the players.csv.gz file
players <- read.csv(gzfile("q2/dataCleaning/players.csv.gz"), stringsAsFactors = FALSE)

nrow(players) # 50149 rows
names(players) # 26 columns

# data cleaning

# Check players are from the UK
british_nations <- c("England", "Scotland", "Wales", "Northern Ireland")
british_players <- players[players$country_of_citizenship %in% british_nations, ]

nrow(british_players) # 3115 rows

# Check players are active in the 2025 season
active_players <- british_players[british_players$last_season == 2025, ]

nrow(active_players) # 824 rows

# Finally remove all rows with missing heights and dates of birth
no_missing <- active_players[!is.na(active_players$height) & !is.na(active_players$date_of_birth), ]
nrow(no_missing) # 699 rows


# Remove impossible height values 
LOWER <- 100
UPPER <- 300
final_data <- no_missing[no_missing$height >= LOWER & no_missing$height <= UPPER, ]

keep <- c("player_id", "name", "height_in_cm", "date_of_birth",
          "country_of_citizenship", "position", "sub_position", "last_season", "current_club_name")
final_data <- final_data[, keep]

nrow(final_data) # 698 rows

#export to csv
write.csv(final_data, "q2/dataCleaning/cleaned_players.csv", row.names = FALSE)
