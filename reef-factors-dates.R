library(tidyverse)
library(lubridate)

moorea_coral <- read_csv(
  "data/moorea_coral.csv",
  na = c("", "NA", "ND") # This vector tells read_csv() which values to interpret as missing data
)
glimpse(moorea_coral)

moorea_fish <- read_csv(
  "data/moorea_fish.csv",
  na = c("", "NA", "ND")
)
glimpse(moorea_fish)


# Part 1.1 -----------------------------------------------------------------

non_coral <- c(
  "Sand",
  "CTB",
  "Macroalgae",
  "Non-coralline Crustose Algae",
  "Unknown or Other"
)

date_to_year <- moorea_coral |>
  filter(
    !Taxonomy_Substrate_or_Functional_Group %in% non_coral &
      Depth < 17
  ) |>
  mutate(Date = (ym(Date))) |>
  mutate(Year = year(Date))


# Part 1.2 -----------------------------------------------------------------

coral_summary <- date_to_year |>
  filter(
    !Taxonomy_Substrate_or_Functional_Group %in% non_coral &
      Depth < 17
  ) |>
  summarize(
    quadrat_cover = sum(Percent_Cover, na.rm = TRUE),
    .by = c(Year, Site, Habitat, Depth, Quad40)
  ) |>
  summarize(
    mean_coral_cover = mean(quadrat_cover),
    .by = c(Year, Site, Habitat)
  ) |>
  arrange(Year, Site, Habitat)


# Part 1.3 ---------------------------------------------------------------

fish_summary <- moorea_fish |>
  filter(Coarse_Trophic == "Primary Consumer") |>
  summarize(
    total_biomass = sum(Biomass, na.rm = TRUE),
    .by = c(Site, Habitat, Year)
  ) |>
  arrange(Year, Site, Habitat)

reef_joined <- inner_join(
  coral_summary,
  fish_summary,
  join_by(Site, Habitat, Year)
)


# Part 2.1 ---------------------------------------------------------------

reef_joined |>
  mutate(Habitat = fct_relevel(Habitat, "Fringing", "Forereef")) |>
  select(Site, Habitat, Year, mean_coral_cover) |>
  pivot_wider(
    names_from = Habitat,
    values_from = mean_coral_cover
  ) |>
  mutate(diff = Forereef - Fringing) |>
  ggplot(mapping = aes(x = diff)) +
  geom_histogram(
    fill = "lightblue3",
    color = "white"
  ) +
  labs(
    x = "Difference in Coral Cover (Forereef - Fringing)",
    y = "Count",
    title = "Difference in Coral Cover Between Habitats"
  ) +
  theme_minimal()


# Part 2.2 ---------------------------------------------------------------

scatterplot <- reef_joined |>
  mutate(Site = fct_reorder(Site, mean_coral_cover)) |>
  ggplot(
    reef_joined,
    mapping = aes(
      mean_coral_cover,
      total_biomass
    )
  ) +
  geom_point() +
  facet_wrap(~Site) +
  labs(
    x = "Mean Coral Cover",
    y = "Total Biomass"
  ) +
  theme_bw()
