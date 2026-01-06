using WiNDCNational, DataFrames, CSV
import WiNDCContainer:aggregate

import MPSGE


X = build_us_table(:summary)

summary, M = calibrate(X) # Calibrate the model

# Write sets to CSV files
elements(summary, :commodity, :sector) |> x -> CSV.write("sets/pre_aggregation.csv", x)


aggregate_sectors = CSV.read("sets/aggregation.csv", DataFrame) |>
    x -> select(x, Not(:description)) |>
    x -> transform(x,
        [:aggregate, :name, :set] .=> ByRow(Symbol) .=> [:aggregate, :name, :set]
    )

X =  aggregate(summary, aggregate_sectors, old_element = :name, new_element = :aggregate) 

M = national_mpsge(X)

MPSGE.solve!(M)

MPSGE.generate_report(M)


##############################

X = build_us_table("summary.yaml")

elements(X, :year) |> x -> sort(x, :name)

summary, M = calibrate(X) # Calibrate the model

aggregate_sectors = CSV.read("sets/aggregation.csv", DataFrame) |>
    x -> select(x, Not(:description)) |>
    x -> transform(x,
        [:aggregate, :name, :set] .=> ByRow(Symbol) .=> [:aggregate, :name, :set]
    )

X =  aggregate(summary, aggregate_sectors, old_element = :name, new_element = :aggregate)

M = national_mpsge(X; year = 2024)

MPSGE.solve!(M)


