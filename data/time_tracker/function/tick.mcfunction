# convert tickPlayed to calcSeconds
execute as @a run scoreboard players operation @s calcSeconds = @s hc_playTick
#execute as @a run scoreboard players operation @s calcSeconds = @s ts_PlayTime
execute as @a run scoreboard players operation @s calcSeconds /= #20 constants

# convert calcSeconds to calcMinutes
execute as @a run scoreboard players operation @s calcMinutes = @s calcSeconds
execute as @a run scoreboard players operation @s calcMinutes /= #60 constants

# convert calcMinutes to calcHours
execute as @a run scoreboard players operation @s calcHours = @s calcMinutes
execute as @a run scoreboard players operation @s calcHours /= #60 constants

# convert calcHours to calcDays
execute as @a run scoreboard players operation @s calcDays = @s calcHours
execute as @a run scoreboard players operation @s calcDays /= #24 constants

# assign data to display scoreboards
execute as @a run scoreboard players operation @s displaySeconds = @s calcSeconds
execute as @a run scoreboard players operation @s displayMinutes = @s calcMinutes
execute as @a run scoreboard players operation @s displayHours = @s calcHours
execute as @a run scoreboard players operation @s displayDays = @s calcDays