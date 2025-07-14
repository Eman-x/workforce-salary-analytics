# Data

This folder is intentionally empty in version control. The raw dataset is **not
committed** (see `.gitignore`).

## Expected file

| File          | Description                                                            |
| ------------- | ---------------------------------------------------------------------- |
| `file_ff.csv` | One row per current employee with `emp_no`, `gender`, `dept_name`, `title`, and `salary`. |

## How to obtain it

`file_ff.csv` is a flattened export of the MySQL **`employees`** sample database
(<https://dev.mysql.com/doc/employee/en/>). After loading that database, run the
master join query in [`sql/desert_ninjas_analysis.sql`](../sql/desert_ninjas_analysis.sql)
(Case Study 2, query 2.1) and export the result to CSV, e.g.:

```bash
mysql -u root -p employees -e "SELECT ... INTO OUTFILE 'file_ff.csv' ..."
```

Place the resulting `file_ff.csv` in this folder, then run the notebook in
[`notebooks/`](../notebooks/).
