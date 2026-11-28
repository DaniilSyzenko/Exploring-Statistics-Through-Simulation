players <- read.csv("cleaned_players.csv")
gk_heights <- players$height_in_cm[players$position == "Goalkeeper"]
def_heights <- players$height_in_cm[players$position == "Defender"]