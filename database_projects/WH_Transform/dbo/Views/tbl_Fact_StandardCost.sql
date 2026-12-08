CREATE OR ALTER VIEW [dbo].[tbl_Fact_StandardCost]
AS
SELECT
      sc.[CMPNY]
    , sc.[Product_ID]
    , sc.[SiteID]
    , sc.[Costing_Version]
    , sc.[accountingcurrency]
    , sc.[ActivationDate]
    , sc.[EndDate]
    , sc.[CurrentActiveCost] 
    -- 2026-11-30: the dimension's effective dates and RecordStatus (2 future, 1 current, 0 earlier)
    , sc.[RecordEffectiveStartDate]
    , sc.[RecordEffectiveEndDate]
    , sc.[RecordStatus]

    , sc.[Direct_Material_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Direct_Material_Cost_Standard]) Direct_Material_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Direct_Material_Cost_Standard]) Direct_Material_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Direct_Material_Cost_Standard]) Direct_Material_Cost_Standard_CNY
    , sc.[Packaging_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Packaging_Cost_Standard]) Packaging_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Packaging_Cost_Standard]) Packaging_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Packaging_Cost_Standard]) Packaging_Cost_Standard_CNY
    , sc.[Direct_Labor_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Direct_Labor_Cost_Standard]) Direct_Labor_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Direct_Labor_Cost_Standard]) Direct_Labor_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Direct_Labor_Cost_Standard]) Direct_Labor_Cost_Standard_CNY
    , sc.[Direct_Utility_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Direct_Utility_Cost_Standard]) Direct_Utility_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Direct_Utility_Cost_Standard]) Direct_Utility_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Direct_Utility_Cost_Standard]) Direct_Utility_Cost_Standard_CNY
    , sc.[Overhead_Warehouse_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Overhead_Warehouse_Cost_Standard]) Overhead_Warehouse_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Overhead_Warehouse_Cost_Standard]) Overhead_Warehouse_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Overhead_Warehouse_Cost_Standard]) Overhead_Warehouse_Cost_Standard_CNY
    , sc.[Overhead_Indirect_Supervisor_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Overhead_Indirect_Supervisor_Cost_Standard]) Overhead_Indirect_Supervisor_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Overhead_Indirect_Supervisor_Cost_Standard]) Overhead_Indirect_Supervisor_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Overhead_Indirect_Supervisor_Cost_Standard]) Overhead_Indirect_Supervisor_Cost_Standard_CNY
    , sc.[Overhead_Quality_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Overhead_Quality_Cost_Standard]) Overhead_Quality_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Overhead_Quality_Cost_Standard]) Overhead_Quality_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Overhead_Quality_Cost_Standard]) Overhead_Quality_Cost_Standard_CNY
    , sc.[Overhead_Maintenance_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Overhead_Maintenance_Cost_Standard]) Overhead_Maintenance_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Overhead_Maintenance_Cost_Standard]) Overhead_Maintenance_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Overhead_Maintenance_Cost_Standard]) Overhead_Maintenance_Cost_Standard_CNY
    , sc.[Overhead_Manufacturing_Admin_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Overhead_Manufacturing_Admin_Cost_Standard]) Overhead_Manufacturing_Admin_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Overhead_Manufacturing_Admin_Cost_Standard]) Overhead_Manufacturing_Admin_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Overhead_Manufacturing_Admin_Cost_Standard]) Overhead_Manufacturing_Admin_Cost_Standard_CNY
    , sc.[Overhead_Depreciation_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Overhead_Depreciation_Cost_Standard]) Overhead_Depreciation_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Overhead_Depreciation_Cost_Standard]) Overhead_Depreciation_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Overhead_Depreciation_Cost_Standard]) Overhead_Depreciation_Cost_Standard_CNY
    , sc.[Overhead_Miscellaneous_Manufacturing_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Overhead_Miscellaneous_Manufacturing_Cost_Standard]) Overhead_Miscellaneous_Manufacturing_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Overhead_Miscellaneous_Manufacturing_Cost_Standard]) Overhead_Miscellaneous_Manufacturing_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Overhead_Miscellaneous_Manufacturing_Cost_Standard]) Overhead_Miscellaneous_Manufacturing_Cost_Standard_CNY
    , sc.[Outside_Processing_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Outside_Processing_Cost_Standard]) Outside_Processing_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Outside_Processing_Cost_Standard]) Outside_Processing_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Outside_Processing_Cost_Standard]) Outside_Processing_Cost_Standard_CNY

    , sc.[Total_Direct_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Total_Direct_Cost_Standard]) Total_Direct_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Total_Direct_Cost_Standard]) Total_Direct_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Total_Direct_Cost_Standard]) Total_Direct_Cost_Standard_CNY
    , sc.[Total_Overhead_Cost_Standard]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[Total_Overhead_Cost_Standard]) Total_Overhead_Cost_Standard_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[Total_Overhead_Cost_Standard]) Total_Overhead_Cost_Standard_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[Total_Overhead_Cost_Standard]) Total_Overhead_Cost_Standard_CNY
    , sc.[TotalCost]
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'USD' THEN 1.0 ELSE erUSD.ExchangeRate END * sc.[TotalCost]) TotalCost_USD
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'EUR' THEN 1.0 ELSE erEUR.ExchangeRate END * sc.[TotalCost]) TotalCost_EUR
    , convert(decimal(38,6), CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) = 'CNY' THEN 1.0 ELSE erCNY.ExchangeRate END * sc.[TotalCost]) TotalCost_CNY

    , sc.[Source]

    , sc.[StandardCostKey]                                  
    , ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
    , ISNULL(dp.ProductKey, -1) HistoricalProductKey
    , ISNULL(dpc.ProductKey, -1) ProductKey
	, ISNULL(ds.SiteKey, -1) SiteKey
    , convert(int, convert(char(8), sc.[ActivationDate],112)) ActivationDateKey
    , convert(int, convert(char(8), sc.[EndDate],112)) EndDateKey
    , convert(int, convert(char(8), sc.[RecordEffectiveEndDate],112)) RecordEffectiveEndDateKey
    -- 2026-11-30: conversion of the 15 cost columns above. Source currency = the cost row's accountingcurrency (blank counts as missing), else the legal entity's.
    -- Rate: WH_Raw.dbo.vwExchangeRate, 'Default global rate', the rate valid on ActivationDate; when ActivationDate is earlier than the first rate of the pair,
    -- the first rate of the pair is used (2026-12-01, Keith). Cost_Rate_Date = the date used (the latest of the three pairs' used dates). Factor 1.0 when the source currency is the target;
    -- NULL when no rate exists (the Cost_*_Rate_Missing column is then 1).
    , ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) Cost_Source_Currency
    , CASE WHEN CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfEUR.first_validfrom THEN erfEUR.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END >= CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfUSD.first_validfrom THEN erfUSD.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END AND CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfEUR.first_validfrom THEN erfEUR.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END >= CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfCNY.first_validfrom THEN erfCNY.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END THEN CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfEUR.first_validfrom THEN erfEUR.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END WHEN CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfCNY.first_validfrom THEN erfCNY.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END >= CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfUSD.first_validfrom THEN erfUSD.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END THEN CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfCNY.first_validfrom THEN erfCNY.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END ELSE CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfUSD.first_validfrom THEN erfUSD.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END END Cost_Rate_Date
    , CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) <> 'USD' AND erUSD.ExchangeRate IS NULL THEN 1 ELSE 0 END Cost_USD_Rate_Missing
    , CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) <> 'EUR' AND erEUR.ExchangeRate IS NULL THEN 1 ELSE 0 END Cost_EUR_Rate_Missing
    , CASE WHEN ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency]) <> 'CNY' AND erCNY.ExchangeRate IS NULL THEN 1 ELSE 0 END Cost_CNY_Rate_Missing

FROM [dbo].[tbl_DIM_StandardCost] AS sc

LEFT JOIN WH_Transform.dbo.tbl_DIM_Product dp
	ON sc.[Product_ID] = dp.Product_ID
		AND sc.[CMPNY] = dp.CMPNY
		AND sc.[ActivationDate] between dp.RecordEffectiveStartDate and dp.RecordEffectiveEndDate

LEFT JOIN WH_Transform.dbo.tbl_DIM_Product dpc
	ON sc.[Product_ID] = dpc.Product_ID
		AND sc.[CMPNY] = dpc.CMPNY
		AND dpc.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Legal_Entity dle
	ON sc.[CMPNY] = dle.CMPNY
		AND dle.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Site ds
	ON sc.[SiteID] = ds.Site_ID
		AND sc.[CMPNY] = ds.CMPNY
		AND ds.RecordStatus=1
-- 2026-11-30: exchange rate joins, one per target currency (one rate row per currency pair, rate type and date; see the plan's uniqueness check)
-- 2026-12-01: erfX gives the first 'Default global rate' date of the pair (one row per pair). The rate is read at the used date = the later of ActivationDate and that first date.
LEFT JOIN (SELECT fromcurrencycode, tocurrencycode, convert(date, MIN(validfrom)) AS first_validfrom
	FROM WH_Raw.dbo.vwExchangeRate
	WHERE exchangeratetype = 'Default global rate'
	GROUP BY fromcurrencycode, tocurrencycode) erfUSD
	ON erfUSD.fromcurrencycode = ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency])
		AND erfUSD.tocurrencycode = 'USD'

LEFT JOIN WH_Raw.dbo.vwExchangeRate erUSD
	ON erUSD.fromcurrencycode = ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency])
		AND erUSD.tocurrencycode = 'USD'
		AND CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfUSD.first_validfrom THEN erfUSD.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END BETWEEN erUSD.validfrom AND erUSD.validto
		AND erUSD.exchangeratetype = 'Default global rate'

LEFT JOIN (SELECT fromcurrencycode, tocurrencycode, convert(date, MIN(validfrom)) AS first_validfrom
	FROM WH_Raw.dbo.vwExchangeRate
	WHERE exchangeratetype = 'Default global rate'
	GROUP BY fromcurrencycode, tocurrencycode) erfEUR
	ON erfEUR.fromcurrencycode = ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency])
		AND erfEUR.tocurrencycode = 'EUR'

LEFT JOIN WH_Raw.dbo.vwExchangeRate erEUR
	ON erEUR.fromcurrencycode = ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency])
		AND erEUR.tocurrencycode = 'EUR'
		AND CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfEUR.first_validfrom THEN erfEUR.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END BETWEEN erEUR.validfrom AND erEUR.validto
		AND erEUR.exchangeratetype = 'Default global rate'

LEFT JOIN (SELECT fromcurrencycode, tocurrencycode, convert(date, MIN(validfrom)) AS first_validfrom
	FROM WH_Raw.dbo.vwExchangeRate
	WHERE exchangeratetype = 'Default global rate'
	GROUP BY fromcurrencycode, tocurrencycode) erfCNY
	ON erfCNY.fromcurrencycode = ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency])
		AND erfCNY.tocurrencycode = 'CNY'

LEFT JOIN WH_Raw.dbo.vwExchangeRate erCNY
	ON erCNY.fromcurrencycode = ISNULL(CASE WHEN sc.[accountingcurrency] = '' THEN NULL ELSE sc.[accountingcurrency] END, dle.[accountingcurrency])
		AND erCNY.tocurrencycode = 'CNY'
		AND CASE WHEN convert(date, convert(char(8), sc.[ActivationDate], 112)) < erfCNY.first_validfrom THEN erfCNY.first_validfrom ELSE convert(date, convert(char(8), sc.[ActivationDate], 112)) END BETWEEN erCNY.validfrom AND erCNY.validto
		AND erCNY.exchangeratetype = 'Default global rate'

where sc.StandardCostKey <> -1
-- 2026-11-30: closed and expired cost records are kept, as today. Closed rows (EndDate before ActivationDate, RecordStatus 0) are kept; the dimension does not hold their original end date (the SCD procedure overwrites EndDate and RecordEffectiveEndDate with ActivationDate minus 1 day when the record disappears from D365).
