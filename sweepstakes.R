# World Cup 2026 Sweepstakes Allocation
# 48 teams, random allocation without replacement
# If people < teams, some people get multiple teams

# --- CONFIGURATION ---

input_file  <- "names.csv"   # CSV with a single column: "name"
output_file <- "results.csv"

names_df <- read.csv(input_file, stringsAsFactors = FALSE)
names    <- names_df[[1]]  # use first column regardless of header name

teams <- c(
  # UEFA (16)
  "Austria", "Belgium", "Bosnia and Herzegovina", "Croatia",
  "Czech Republic", "England", "France", "Germany",
  "Netherlands", "Norway", "Portugal", "Scotland",
  "Spain", "Sweden", "Switzerland", "Turkey",
  # CONMEBOL (6)
  "Argentina", "Brazil", "Colombia", "Ecuador", "Paraguay", "Uruguay",
  # CONCACAF (6)
  "Canada", "Curaçao", "Haiti", "Mexico", "Panama", "USA",
  # AFC (9)
  "Australia", "Iran", "Iraq", "Japan", "Jordan",
  "Qatar", "Saudi Arabia", "South Korea", "Uzbekistan",
  # CAF (10)
  "Algeria", "Cape Verde", "DR Congo", "Egypt", "Ghana",
  "Ivory Coast", "Morocco", "Senegal", "South Africa", "Tunisia",
  # OFC (1)
  "New Zealand"
)

# --- ALLOCATION ---

set.seed(NULL)  # truly random each run; replace with set.seed(42) for reproducibility

n_people <- length(names)
n_teams  <- length(teams)

if (n_people == 0) stop("No names provided.")
if (n_teams  == 0) stop("No teams provided.")

shuffled_teams <- sample(teams)  # random permutation without replacement

# Distribute teams round-robin so extras go to the first few people
assignment <- split(shuffled_teams, (seq_along(shuffled_teams) - 1) %% n_people + 1)
names(assignment) <- names[as.integer(names(assignment))]

# --- OUTPUT ---

rows <- lapply(names, function(person) {
  data.frame(
    name  = person,
    teams = paste(assignment[[person]], collapse = ", "),
    stringsAsFactors = FALSE
  )
})
results <- do.call(rbind, rows)

write.csv(results, output_file, row.names = FALSE)

cat(sprintf("Saved results to %s\n", output_file))
cat(sprintf("%d teams allocated to %d participants\n", n_teams, n_people))
cat(sprintf("Base allocation: %d team(s) each", floor(n_teams / n_people)))
if (n_teams %% n_people != 0) {
  cat(sprintf(", first %d person(s) get an extra team", n_teams %% n_people))
}
cat("\n")
