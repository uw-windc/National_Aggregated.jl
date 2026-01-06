# Load the necessary packages
using WiNDCNational, DataFrames, CSV
import WiNDCContainer:aggregate
import MPSGE

# Build the summary-level US table
X = build_us_table(:summary)

# Calibrate the model
summary, M = calibrate(X) 

# Write sets to CSV files, modify this file to define aggregation
elements(summary, :commodity, :sector) |> x -> CSV.write("sets/pre_aggregation.csv", x)

# Load the aggregation definitions. 
aggregate_sectors = CSV.read("sets/aggregation.csv", DataFrame, select = [:aggregate, :name, :set], types = Symbol)

# Aggregate the commodities/sectors based on the definitions
X =  aggregate(summary, aggregate_sectors, old_element = :name, new_element = :aggregate) 

# Create the national MPSGE model
M = national_mpsge(X)

# Solve the model
MPSGE.solve!(M; cumulative_iteration_limit=0)

# Generate the report
MPSGE.generate_report(M)

# Set a shock with a 30% import tariff rate
MPSGE.set_value!(M[:Import_Tariff], .3)

# Re-solve the model with the shock
MPSGE.solve!(M; cumulative_iteration_limit=0)

# Build a new table accounting for the shock
Y = WiNDCNational.reconstruct_table(X, M)



df = innerjoin(
  table(X, :year => 2023),
  table(Y, :year => 2023),
  on = [:row, :col, :year, :parameter],
  renamecols = "_benchmark" => "_counterfactual"
)
