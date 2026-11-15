# 05_figures.R
# Generate figures used to inspect and report the analysis

source("R/00_setup.R")

input_file <- file.path(
  "data", "processed", "dat_growth_gas_exchange.rds"
)

if (!file.exists(input_file)) {
  stop("Run R/04_specific_gas_exchange.R first.")
}

dat_growth <- readRDS(input_file)

# ------------------------------------------------------------
# Figure 1: RQ, feed and selected process variables
# ------------------------------------------------------------

plot_process <- dat_growth %>%
  select(
    `Source.Name`,
    time_h,
    RQ,
    OUR,
    CER,
    Feed1,
    Capacitance,
    Ethanol
  ) %>%
  pivot_longer(
    cols = c(RQ, OUR, CER, Feed1, Capacitance, Ethanol),
    names_to = "Variable",
    values_to = "Value"
  )

p_process <- ggplot(
  plot_process,
  aes(
    x = time_h,
    y = Value,
    colour = `Source.Name`,
    group = `Source.Name`
  )
) +
  geom_line(
    linewidth = 0.7,
    na.rm = TRUE
  ) +
  geom_hline(
    data = subset(plot_process, Variable == "RQ"),
    aes(yintercept = RQ_setpoint),
    linetype = "dashed",
    colour = "black",
    linewidth = 0.5,
    inherit.aes = FALSE
  ) +
  geom_text(
    data = data.frame(
      Variable = "RQ",
      x = Inf,
      y = RQ_setpoint,
      label = paste0("RQ setpoint = ", RQ_setpoint)
    ),
    aes(
      x = x,
      y = y,
      label = label
    ),
    hjust = 1.05,
    vjust = -0.5,
    colour = "black",
    size = 3.5,
    inherit.aes = FALSE
  ) +
  facet_grid(
    Variable ~ .,
    scales = "free_y",
    labeller = as_labeller(c(
      RQ = "RQ",
      OUR = "OUR (mmol kg⁻¹ h⁻¹)",
      CER = "CER (mmol kg⁻¹ h⁻¹)",
      Feed1 = "Feed pump speed (rpm)",
      Ethanol = "Ethanol (ppm)",
      Capacitance = "Capacitance (pF cm⁻¹)"
    ))
  ) +
  scale_x_continuous(
    breaks = seq(
      0,
      ceiling(max(dat_growth$time_h, na.rm = TRUE) / 12) * 12,
      by = 12
    )
  ) +
  labs(
    x = "Fed-batch time (h)",
    y = NULL,
    colour = ""
  ) +
  theme_bw(base_size = 11) +
  theme(
    strip.background = element_blank(),
    strip.text = element_text(face = "bold"),
    legend.position = "bottom",
    panel.spacing = unit(0.8, "lines")
  )

print(p_process)


# ------------------------------------------------------------
# Figure 2: Raw and LOESS-smoothed DCW
# ------------------------------------------------------------

p_dcw <- ggplot(
  dat_growth,
  aes(
    x = time_h,
    colour = `Source.Name`,
    group = `Source.Name`
  )
) +
  geom_line(
    aes(y = DCW_cap, linetype = "Raw DCW"),
    linewidth = 0.35,
    alpha = 0.35
  ) +
  geom_line(
    aes(y = DCW_smooth, linetype = "LOESS-smoothed DCW"),
    linewidth = 0.9
  ) +
  scale_linetype_manual(
    values = c(
      "Raw DCW" = "dotted",
      "LOESS-smoothed DCW" = "solid"
    )
  ) +
  scale_x_continuous(
    breaks = seq(
      0,
      ceiling(max(dat_growth$time_h, na.rm = TRUE) / 12) * 12,
      by = 12
    )
  ) +
  labs(
    x = "Fed-batch time (h)",
    y = expression(DCW~"(g kg"^{-1}*")"),
    colour = "",
    linetype = ""
  ) +
  theme_bw(base_size = 11) +
  theme(
    legend.position = "bottom"
  )

print(p_dcw)


# ------------------------------------------------------------
# Figure 3: qO2 and qCO2
# ------------------------------------------------------------

dat_q_plot <- dat_growth %>%
  select(
    time_h,
    `Source.Name`,
    qO2,
    qCO2
  ) %>%
  pivot_longer(
    cols = c(qO2, qCO2),
    names_to = "Variable",
    values_to = "Specific_rate"
  )

p_q <- ggplot(
  dat_q_plot,
  aes(
    x = time_h,
    y = Specific_rate,
    colour = `Source.Name`,
    linetype = Variable
  )
) +
  geom_line(
    linewidth = 0.6,
    na.rm = TRUE
  ) +
  scale_x_continuous(
    breaks = seq(
      0,
      ceiling(max(dat_growth$time_h, na.rm = TRUE) / 12) * 12,
      by = 12
    )
  ) +
  labs(
    x = "Fed-batch time (h)",
    y = expression(
      "Specific rate (mmol g"^{-1}*" h"^{-1}*")"
    ),
    colour = "Run",
    linetype = ""
  ) +
  scale_linetype_manual(
    values = c(
      qO2 = "solid",
      qCO2 = "dashed"
    ),
    labels = c(
      qO2 = expression(q[O[2]]),
      qCO2 = expression(q[CO[2]])
    )
  ) +
  theme_classic() +
  theme(
    legend.position = "top"
  )

print(p_q)



# ------------------------------------------------------------
# Figure 4: Raw and filtered weight
# ------------------------------------------------------------

dat_weight_plot <- dat_growth %>%
  select(
    time_h,
    `Source.Name`,
    Weight,
    Weight_filtered
  ) %>%
  pivot_longer(
    cols = c(Weight, Weight_filtered),
    names_to = "Variable",
    values_to = "Weight_value"
  ) %>%
  mutate(
    Variable = factor(
      Variable,
      levels = c("Weight", "Weight_filtered"),
      labels = c("Raw", "Filtered")
    )
  )

p_weight <- ggplot(
  dat_weight_plot,
  aes(
    x = time_h,
    y = Weight_value,
    colour = `Source.Name`,
    group = `Source.Name`
  )
) +
  geom_line(
    linewidth = 0.6,
    na.rm = TRUE
  ) +
  facet_grid(
    Variable ~ .,
    scales = "free_y"
  ) +
  scale_x_continuous(
    breaks = seq(
      0,
      ceiling(max(dat_growth$time_h, na.rm = TRUE) / 12) * 12,
      by = 12
    )
  ) +
  labs(
    x = "Fed-batch time (h)",
    y = "Weight (kg)",
    colour = ""
  ) +
  theme_bw(base_size = 11) +
  theme(
    legend.position = "bottom",
    strip.background = element_blank(),
    strip.text.y = element_text(
      angle = 90,
      face = "bold"
    ),
    panel.spacing.y = unit(0.3, "lines")
  )

print(p_weight)


# ------------------------------------------------------------
# Figure 5: Specific growth rate
# ------------------------------------------------------------

growth_file <- file.path(
  "data", "processed", "dat_growth_1h.rds"
)

if (file.exists(growth_file)) {
  
  dat_growth_1h <- readRDS(growth_file)
  
  p_growth <- ggplot(
    dat_growth_1h,
    aes(
      x = time_h,
      y = Growth_rate_1h,
      colour = `Source.Name`
    )
  ) +
    geom_line(
      linewidth = 0.6,
      na.rm = TRUE
    ) +
    labs(
      x = "Fed-batch time (h)",
      y = expression(mu~"(h"^{-1}*")"),
      colour = "Run"
    ) +
    theme_classic() +
    theme(
      legend.position = "top"
    )
  
  print(p_growth)
  
} else {
  
  warning(
    "Growth-rate file not found. ",
    "Run R/03_growth_rate.R to generate Figure 5."
  )
}


# ------------------------------------------------------------
# Export figures
# ------------------------------------------------------------

ggsave(
  file.path("figures", "Figure1_process_profiles.png"),
  p_process,
  width = 8,
  height = 10,
  dpi = 300
)

ggsave(
  file.path("figures", "Figure2_dcw_smoothing.png"),
  p_dcw,
  width = 8,
  height = 5,
  dpi = 300
)

ggsave(
  file.path("figures", "Figure3_qO2_qCO2.png"),
  p_q,
  width = 8,
  height = 5,
  dpi = 300
)

ggsave(
  file.path("figures", "Figure4_weight_filtering.png"),
  p_weight,
  width = 8,
  height = 5,
  dpi = 300
)

if (exists("p_growth")) {
  ggsave(
    file.path("figures", "Figure5_growth_rate.png"),
    p_growth,
    width = 8,
    height = 5,
    dpi = 300
  )
}

