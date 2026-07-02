# 📊 Logistics Association Memberships - Data Cleaning & Integration Project

## 📖 Project Overview
A comprehensive data cleaning and integration project for logistics association membership data from two different sources (GLA and ABC).

---

## 🎯 Objectives
- Import data from CSV files into SQL Server
- Clean and standardize data (remove `$`, `,`, fix dates)
- Remove duplicates and correct data errors
- Merge two datasets into a unified table
- Generate analytical reports

---

## 🛠️ Tools Used
| Tool | Purpose |
|------|---------|
| **SQL Server 2019** | Database Management |
| **SQL Server Management Studio (SSMS)** | Development Environment |
| **CSV** | Data Source Format |

---

## 📊 Data Sources
| Source | File | Records |
|--------|------|---------|
| GLA | `GLA_Members.csv` | 82 |
| ABC | `ABC_Members.csv` | 62 |

---

## 🔧 Data Cleaning Steps
1. **Remove Special Characters**: Eliminated `$`, `,` from monetary values
2. **Standardize Dates**: Converted to `DATE` format using `TRY_CONVERT`
3. **Remove Duplicates**: Removed duplicate `Member_ID` (100027)
4. **Fix Typos**: Corrected `{rofessional Member` → `Professional Member`
5. **Handle NULLs**: Managed missing values appropriately

---

## 📈 Final Results
```sql
Total Records: 144
Total Revenue: $28,681.00
Average Dues: $200.57
Max Dues: $999.00
Min Dues: $2.00


## 📊 Sample Query Results

| Total_Members | Total_Revenue | Average_Dues | Min_Dues | Max_Dues |
|---------------|---------------|--------------|----------|----------|
| 143 | 28681.00 | 200.57 | 2.00 | 999.00 |

### 📈 Distribution by Source

| Source_System | Member_Count | Total_Dues |
|---------------|--------------|------------|
| ABC | 62 | 12000.00 |
| GLA | 81 | 16681.00 |

## 👤 Author

**Khaled Haj Abed**  
[LinkedIn](https://www.linkedin.com/in/khaled-hajabed)  
[GitHub](https://github.com/khaledhajabed)

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.