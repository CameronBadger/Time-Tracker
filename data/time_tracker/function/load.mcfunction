tellraw @a {"text":"[Time Tracker] Loaded","color":"gold"}

# create overall time tracker scoreboard
scoreboard objectives add tickPlayed minecraft.custom:minecraft.play_time

# create sub unit trackers
scoreboard objectives add calcSeconds dummy
scoreboard objectives add calcMinutes dummy
scoreboard objectives add calcHours dummy
scoreboard objectives add calcDays dummy

# create display boards for each variable
scoreboard objectives add displaySeconds dummy {"text":"Seconds Played","color":"gray"}
scoreboard objectives add displayMinutes dummy {"text":"Minutes Played","color":"gray"}
scoreboard objectives add displayHours dummy {"text":"Hours Played","color":"gray"}
scoreboard objectives add displayDays dummy {"text":"Days Played","color":"gray"}

# create unit conversions
scoreboard objectives add 60conversion dummy
scoreboard objectives add 20conversion dummy
scoreboard objectives add 24conversion dummy

scoreboard objectives add constants dummy
scoreboard players set #60 constants 60
scoreboard players set #20 constants 20
scoreboard players set #24 constants 24