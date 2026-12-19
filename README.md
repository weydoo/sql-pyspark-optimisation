# Melbourne Airbnb occupancy analysis

**PySpark · Databricks · Team project**

Which Melbourne neighbourhoods rank highest by estimated Airbnb occupancy, and how does the way Spark distributes the data affect runtime?

## From reviews to neighbourhood rankings

I co-developed a pipeline that uses 2025 Airbnb reviews to estimate occupancy. It uses broadcast joins to combine data and window functions to rank neighbourhoods.

Reviews provide an indirect measure of occupancy. A stay may produce no review, so differences in review rates can affect the rankings.

## Testing the effect of partitioning

I tested repartitioning by listing ID across three dataset sizes. Grouping records for the same listing can help later operations, but moving those records between partitions also takes time.

| Largest dataset | Runtime |
| --- | ---: |
| Before repartitioning | 19.05 s |
| After repartitioning by listing ID | 17.68 s |
| **Time saved** | **1.37 s (7.2%)** |

The reduction is relative to the original 19.05-second run. The result applies to this workload and dataset size. A repeat benchmark should keep cluster configuration and cache state consistent across runs.

---

[More projects by Vedang Goyal](https://github.com/weydoo)
