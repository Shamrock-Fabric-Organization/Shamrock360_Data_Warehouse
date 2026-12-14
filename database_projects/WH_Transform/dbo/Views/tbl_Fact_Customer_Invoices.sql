
CREATE OR ALTER       VIEW [dbo].[tbl_Fact_Customer_Invoices]
as
select  cit.dataareaid CMPNY  
, cit.invoiceid  Invoice_ID
, cit.invoicedate InvoiceDate
, convert(int, convert(char(8), cit.invoicedate,112)) InvoiceDateKey
, cit.salesid Sales_ID
, cij.orderaccount  Order_Account
, cij.invoiceaccount Invoice_Account
, cij.taxgroup Tax_Group
, PAV.COUNTRYREGIONID Country
, cit.name Invoice_Line_Name
, cij.invoiceamount InvoiceAmount
-- Txn basis (FROM cit.currencycode) — converted InvoiceAmount
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * cij.invoiceamount InvoiceAmount_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * cij.invoiceamount InvoiceAmount_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * cij.invoiceamount InvoiceAmount_CNY
, cij.invoiceamountmst InvoiceAmountMST
, mt_freight.calculatedamount Freight 
-- Txn basis (FROM cit.currencycode) — MarkupTrans.CalculatedAmount = AmountCur = txn ccy
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * mt_freight.calculatedamount Freight_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * mt_freight.calculatedamount Freight_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * mt_freight.calculatedamount Freight_CNY
, mt_fuelchg.calculatedamount Fuel_Charge
-- Txn basis (FROM cit.currencycode) — converted Fuel_Charge
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * mt_fuelchg.calculatedamount Fuel_Charge_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * mt_fuelchg.calculatedamount Fuel_Charge_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * mt_fuelchg.calculatedamount Fuel_Charge_CNY

, mt_Comms.calculatedamount  Comms
-- Txn basis (FROM cit.currencycode) — converted Comms
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * mt_Comms.calculatedamount Comms_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * mt_Comms.calculatedamount Comms_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * mt_Comms.calculatedamount Comms_CNY
, mt_PLT_Brk_Ch.calculatedamount PLT_Brk_Ch
-- Txn basis (FROM cit.currencycode) — converted PLT_Brk_Ch
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * mt_PLT_Brk_Ch.calculatedamount PLT_Brk_Ch_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * mt_PLT_Brk_Ch.calculatedamount PLT_Brk_Ch_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * mt_PLT_Brk_Ch.calculatedamount PLT_Brk_Ch_CNY
, mt_Tariff_SC.calculatedamount  Tariff_SC
-- Txn basis (FROM cit.currencycode) — converted Tariff_SC
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * mt_Tariff_SC.calculatedamount Tariff_SC_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * mt_Tariff_SC.calculatedamount Tariff_SC_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * mt_Tariff_SC.calculatedamount Tariff_SC_CNY
-- custinvoicejour header fields: first invoice line only (via cij2, matches cit.linenum = min_ln.min_linenumber), NULL on other lines

, cij2.summarkup SumMarkup
-- Txn basis (FROM cit.currencycode) — converted SumMarkup
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * cij2.summarkup SumMarkup_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * cij2.summarkup SumMarkup_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * cij2.summarkup SumMarkup_CNY
, cij2.sumtax SumTax
-- Txn basis (FROM cit.currencycode) — converted SumTax
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * cij2.sumtax SumTax_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * cij2.sumtax SumTax_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * cij2.sumtax SumTax_CNY
, cij2.salesbalance SalesBalance
-- Txn basis (FROM cit.currencycode) — converted SalesBalance
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * cij2.salesbalance SalesBalance_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * cij2.salesbalance SalesBalance_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * cij2.salesbalance SalesBalance_CNY


, cit.linenum LineNumber
, cit.itemid Product_ID
, id.inventsiteid  Site_ID
, id.inventlocationid Warehouse_ID
, cit.lineamount LineAmount
-- Txn basis (FROM cit.currencycode) — converted LineAmount
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * cit.lineamount LineAmount_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * cit.lineamount LineAmount_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * cit.lineamount LineAmount_CNY
, cit.lineamountmst LineAmountMST
, cit.currencycode Currency_Code
, cit.salesunit 
--, CASE WHEN left( cit.invoiceid ,2) = 'FT' and cit.qty=1 then cij.qty else cit.qty end Qty
, cit.qty Qty
     , CASE
         WHEN cit.salesunit = 'lb' THEN 1                                               -- already in LB
         WHEN UOMC_lb.UOMConversionFactor IS NOT NULL THEN UOMC_lb.UOMConversionFactor  -- direct sales-unit -> LB conversion
         ELSE (case when cit.salesunit = 'kg' then 1 else UOMC_kg.UOMConversionFactor end) * 2.20462262185 -- fallback: convert KG -> LB (1 / 0.45359237)
       END * cit.qty      Quantity_LBs

     , CASE
         WHEN cit.salesunit = 'kg' THEN 1                                               -- already in KG
         WHEN UOMC_kg.UOMConversionFactor IS NOT NULL THEN UOMC_kg.UOMConversionFactor  -- direct sales-unit -> KG conversion
         ELSE (case when cit.salesunit = 'lb' then 1 else UOMC_lb.UOMConversionFactor end ) * 0.45359237  -- fallback: convert LBs -> KG
       END * cit.qty      Quantity_KGs
--,cit.inventqty

, cit.salesprice SalesPrice
-- Txn basis (FROM cit.currencycode) — converted SalesPrice
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * cit.salesprice SalesPrice_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * cit.salesprice SalesPrice_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * cit.salesprice SalesPrice_CNY
, itcost.costamountposted CostAmount
-- Cost/MST basis (FROM dle.accountingcurrency) — InventTrans costamountposted = AmountMST
, CASE WHEN dle.accountingcurrency = 'USD' THEN 1.0 ELSE erCostUSD.ExchangeRate END * itcost.costamountposted CostAmount_USD
, CASE WHEN dle.accountingcurrency = 'EUR' THEN 1.0 ELSE erCostEUR.ExchangeRate END * itcost.costamountposted CostAmount_EUR
, CASE WHEN dle.accountingcurrency = 'CNY' THEN 1.0 ELSE erCostCNY.ExchangeRate END * itcost.costamountposted CostAmount_CNY
, itcost.costamountphysical CostAmountPhysical
-- Cost/MST basis (FROM dle.accountingcurrency) — InventTrans costamountphysical = AmountMST
, CASE WHEN dle.accountingcurrency = 'USD' THEN 1.0 ELSE erCostUSD.ExchangeRate END * itcost.costamountphysical CostAmountPhysical_USD
, CASE WHEN dle.accountingcurrency = 'EUR' THEN 1.0 ELSE erCostEUR.ExchangeRate END * itcost.costamountphysical CostAmountPhysical_EUR
, CASE WHEN dle.accountingcurrency = 'CNY' THEN 1.0 ELSE erCostCNY.ExchangeRate END * itcost.costamountphysical CostAmountPhysical_CNY
, cit.lineamount + isnull(itcost.costamountposted,0) Margin  
-- NOTE: Margin is MIXED-basis (lineamount = txn ccy + costamountposted = MST/accounting ccy).
-- recompute from converted parts, e.g. USD: LineAmount_USD + ISNULL(CostAmount_USD, 0).  
, CASE WHEN cit.currencycode = 'USD' THEN 1.0 ELSE erTxnUSD.ExchangeRate END * cit.lineamount 
+ ISNULL(CASE WHEN dle.accountingcurrency = 'USD' THEN 1.0 ELSE erCostUSD.ExchangeRate END * itcost.costamountposted, 0) Margin_USD
, CASE WHEN cit.currencycode = 'EUR' THEN 1.0 ELSE erTxnEUR.ExchangeRate END * cit.lineamount 
+ ISNULL(CASE WHEN dle.accountingcurrency = 'EUR' THEN 1.0 ELSE erCostEUR.ExchangeRate END * itcost.costamountposted, 0) Margin_EUR
, CASE WHEN cit.currencycode = 'CNY' THEN 1.0 ELSE erTxnCNY.ExchangeRate END * cit.lineamount 
+ ISNULL(CASE WHEN dle.accountingcurrency = 'CNY' THEN 1.0 ELSE erCostCNY.ExchangeRate END * itcost.costamountposted, 0) Margin_CNY

, cit.inventtransid InventTransID
, cit.inventdimid InventDimID
, cij.postedstate  postedstateID
, cij.postedstate_$label PostedState
,'D365FO'		Source

, ISNULL(dc.CustomerKey, -1) CustomerKey
, ISNULL(dic.CustomerKey, -1) InvoiceCustomerKey
, ISNULL(dp.ProductKey, -1) ProductKey
, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
, ISNULL(ds.SiteKey, -1) SiteKey
-- 2026-12-09: added WarehouseKey (warehouse of the invoice line: company + Warehouse_ID, version in effect at createddatetime; unknown member -1).
, ISNULL(dw.WarehouseKey, -1) WarehouseKey
, COALESCE(dsc.StandardCostKey, dsc2.StandardCostKey, -1) StandardCostKey
, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
, ISNULL(dso.SalesOrderKey, -1) SalesOrderKey
	, ISNULL(da.AddressKey, -1) DeliveryAddressKey
	, ISNULL(dect.EmployeeKey, -1) CustAcct_EmployeeKey
	, ISNULL(dinv.InvoiceKey, -1) InvoiceKey

-- =========================== ADDED: currency-conversion audit columns ===========================
-- FROM-currency audit columns (one per basis) so converted values are self-documenting.
, cit.currencycode        AS Txn_Source_Currency      -- FROM currency for all Txn-basis converts
, dle.accountingcurrency  AS Cost_Source_Currency     -- FROM currency for all Cost/MST-basis converts

-- Rate_Missing flags: 1 when a NON-identity conversion found no matching rate row (else 0).
-- (Identity convert, e.g. source = target, never needs a rate, so it is never flagged missing.)
, CASE WHEN cit.currencycode <> 'USD' AND erTxnUSD.ExchangeRate IS NULL THEN 1 ELSE 0 END AS Txn_USD_Rate_Missing
, CASE WHEN cit.currencycode <> 'EUR' AND erTxnEUR.ExchangeRate IS NULL THEN 1 ELSE 0 END AS Txn_EUR_Rate_Missing
, CASE WHEN cit.currencycode <> 'CNY' AND erTxnCNY.ExchangeRate IS NULL THEN 1 ELSE 0 END AS Txn_CNY_Rate_Missing
, CASE WHEN dle.accountingcurrency <> 'USD' AND erCostUSD.ExchangeRate IS NULL THEN 1 ELSE 0 END AS Cost_USD_Rate_Missing
, CASE WHEN dle.accountingcurrency <> 'EUR' AND erCostEUR.ExchangeRate IS NULL THEN 1 ELSE 0 END AS Cost_EUR_Rate_Missing
, CASE WHEN dle.accountingcurrency <> 'CNY' AND erCostCNY.ExchangeRate IS NULL THEN 1 ELSE 0 END AS Cost_CNY_Rate_Missing
-- ================================================================================================

from WH_Raw.dbo.custinvoicetrans cit
join (select dataareaid , invoiceid  , invoicedate , isnull(case when salesid = '' then null else salesid end, 'none') salesid, min(linenum) min_linenumber   -- a blank counts as NULL. The D365 link can store a blank as '' instead of NULL.
        from WH_Raw.dbo.custinvoicetrans 
        group by dataareaid , invoiceid  , invoicedate , isnull(case when salesid = '' then null else salesid end, 'none')   -- a blank counts as NULL. The D365 link can store a blank as '' instead of NULL.
        ) min_ln
  on cit.dataareaid = min_ln.dataareaid
    and cit.invoiceid = min_ln.invoiceid
    and cit.invoicedate = min_ln.invoicedate
    and isnull(case when cit.salesid = '' then null else cit.salesid end,'none') = isnull(min_ln.salesid,'none')   -- a blank counts as NULL. The D365 link can store a blank as '' instead of NULL.
join WH_Raw.dbo.custinvoicejour cij
  on cit.dataareaid = cij.dataareaid
    and cit.invoiceid = cij.invoiceid
    and isnull(case when cit.salesid = '' then null else cit.salesid end,'none') = isnull(case when cij.salesid = '' then null else cij.salesid end,'none')   -- a blank counts as NULL. The D365 link can store a blank as '' instead of NULL.
    and cit.invoicedate = cij.invoicedate

left JOIN WH_Raw.dbo.InventTable IT
	ON cit.itemid = IT.itemid
		AND cit.dataareaid = IT.dataareaid

left join (WH_Raw.dbo.custinvoicejour cij2
        -- markuptrans can hold more than one row per journal and markupcode (e.g. two Freight rows on one invoice).
        -- Each join below sums to one row per journal (transrecid), so the first invoice line is not repeated.
        -- Amounts are summed, so a repeated markupcode shows its total.
        left JOIN (select transrecid, sum(calculatedamount) calculatedamount
                   from WH_Raw.dbo.markuptrans
                   where markupcode = 'Freight'
                     and transtableid = 11259
                   group by transrecid) mt_freight
          on cij2.recid = mt_freight.transrecid
        left JOIN (select transrecid, sum(calculatedamount) calculatedamount
                   from WH_Raw.dbo.markuptrans
                   where markupcode = 'Fuel Chrg'
                     and transtableid = 11259
                   group by transrecid) mt_fuelchg
          on cij2.recid = mt_fuelchg.transrecid

        left JOIN (select transrecid, sum(calculatedamount) calculatedamount
                   from WH_Raw.dbo.markuptrans
                   where markupcode = 'Comms'
                     and transtableid = 11259
                   group by transrecid) mt_Comms
          on cij2.recid = mt_Comms.transrecid
        left JOIN (select transrecid, sum(calculatedamount) calculatedamount
                   from WH_Raw.dbo.markuptrans
                   where markupcode = 'PLT Brk Ch'
                     and transtableid = 11259
                   group by transrecid) mt_PLT_Brk_Ch
          on cij2.recid = mt_PLT_Brk_Ch.transrecid
        left JOIN (select transrecid, sum(calculatedamount) calculatedamount
                   from WH_Raw.dbo.markuptrans
                   where markupcode = 'Tariff SC'
                     and transtableid = 11259
                   group by transrecid) mt_Tariff_SC
          on cij2.recid = mt_Tariff_SC.transrecid
            )
  on cit.dataareaid = cij2.dataareaid
    and cit.invoiceid = cij2.invoiceid
    and isnull(case when cit.salesid = '' then null else cit.salesid end,'none') = isnull(case when cij2.salesid = '' then null else cij2.salesid end,'none')   -- a blank counts as NULL. The D365 link can store a blank as '' instead of NULL.
    and cit.invoicedate = cij2.invoicedate
    and cit.linenum = min_ln.min_linenumber

------join (WH_Raw.dbo.custinvoicejour cij
------        left JOIN WH_Raw.dbo.markuptrans mt_freight
------          on cij.recid = mt_freight.transrecid
------            and mt_freight.markupcode = 'Freight'
------            and mt_freight.transtableid = 11259
------        left JOIN WH_Raw.dbo.markuptrans mt_fuelchg
------          on cij.recid = mt_fuelchg.transrecid
------            and mt_fuelchg.markupcode = 'Fuel Chrg'
------            and mt_fuelchg.transtableid = 11259)
------  on cit.dataareaid = cij.dataareaid
------    and cit.invoiceid = cij.invoiceid
------    and cit.salesid = cij.salesid
------    and cit.invoicedate = cij.invoicedate

left join 
    (select ito.dataareaid, ito.inventtransid, sum(it.costamountposted) costamountposted  --InventTrans Records aggregated to get the cost
    , sum(it.costamountphysical) costamountphysical
    from WH_Raw.dbo.inventtransorigin ito
     join WH_Raw.dbo.inventtrans it
      on ito.recid = it.inventtransorigin
        and ito.dataareaid = it.dataareaid
        and it.statusissue=1
    group by ito.dataareaid, ito.inventtransid
    ) itcost
      on cit.inventtransid = itcost.inventtransid
        and cit.dataareaid = itcost.dataareaid
left join WH_Raw.dbo.LogisticsPostalAddressView PAV
  on pav.recid = cij.deliverypostaladdress
left join WH_Raw.dbo.inventdim id
  on cit.dataareaid = id.dataareaid
    and cit.inventdimid = id.inventdimid
 
LEFT JOIN WH_Raw.dbo.vwUnitOfMeasureConversion UOMC_lb
    ON IT.product = UOMC_lb.product
	    AND cit.salesunit = UOMC_lb.SYMBOLFROM
		AND UOMC_lb.SYMBOLTO = 'lb'
 
 LEFT JOIN WH_Raw.dbo.vwUnitOfMeasureConversion UOMC_kg
     ON IT.product = UOMC_kg.product
         AND cit.salesunit = UOMC_kg.SYMBOLFROM
         AND UOMC_kg.SYMBOLTO = 'kg'

 
LEFT JOIN WH_Transform.dbo.tbl_DIM_Customer dc
	ON cij.orderaccount = dc.Customer_ID
		AND cit.dataareaid = dc.CMPNY
		AND cit.createddatetime between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

LEFT JOIN WH_Transform.dbo.tbl_DIM_Customer dic
	ON cij.invoiceaccount = dic.Customer_ID
		AND cit.dataareaid = dic.CMPNY
		AND cit.createddatetime between dic.RecordEffectiveStartDate and dic.RecordEffectiveEndDate

LEFT JOIN WH_Transform.dbo.tbl_DIM_Product dp
	ON cit.itemid = dp.Product_ID
		AND cit.dataareaid = dp.CMPNY
		AND cit.createddatetime between dp.RecordEffectiveStartDate and dp.RecordEffectiveEndDate

LEFT JOIN WH_Transform.dbo.tbl_DIM_Legal_Entity dle
	ON cit.dataareaid = dle.CMPNY
		AND dle.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Site ds
	ON ID.inventsiteid = ds.Site_ID
		AND cit.dataareaid = ds.CMPNY
		AND ds.RecordStatus=1

-- 2026-12-09: join for WarehouseKey. Same historic form as the customer, product and invoice-customer joins: company, Warehouse_ID (id.inventlocationid), createddatetime inside the version range. LEFT join: no match gives -1 and the row stays.
LEFT JOIN WH_Transform.dbo.tbl_DIM_Warehouse dw
	ON cit.dataareaid = dw.CMPNY
		AND id.inventlocationid = dw.Warehouse_ID
		AND cit.createddatetime between dw.RecordEffectiveStartDate and dw.RecordEffectiveEndDate


        
LEFT JOIN WH_Transform.dbo.tbl_DIM_StandardCost dsc
	ON cit.itemid = dsc.Product_ID
		AND cit.dataareaid = dsc.CMPNY
		AND ID.inventsiteid = dsc.siteid
		AND cit.createddatetime between dsc.activationdate and dsc.EndDate --dsc.RecordEffectiveStartDate and dsc.RecordEffectiveEndDate

LEFT JOIN WH_Raw.dbo.vwinventitempriceagg iip
    ON cit.dataareaid = IIP.dataareaid
    and cit.itemid = IIP.itemid
    and ID.inventsiteid = IIP.inventsiteid
    and cit.createddatetime between IIP.activationdate and IIP.todate
    and iip.pricetype=0
    
------LEFT JOIN WH_Transform.dbo.tbl_DIM_StandardCost dsc2
------	ON cit.itemid = dsc2.Product_ID
------		AND cit.dataareaid = dsc2.CMPNY
------		AND ID.inventsiteid != dsc2.siteid
------		----AND ROUND(IIP.PricePerUnit,2) = ROUND(dsc2.TotalCost,2)
------		--AND ROUND(IIP.PricePerUnit,2,1) = ROUND(dsc2.TotalCost,2,1)
------		AND ROUND(IIP.PricePerUnit,2,1) between (ROUND(dsc2.TotalCost,2,1) - 0.01) and (ROUND(dsc2.TotalCost,2,1) + 0.01)
------		AND cit.createddatetime between dsc2.RecordEffectiveStartDate and dsc2.RecordEffectiveEndDate

-- OUTER APPLY: limits to 1 dsc2 row per sales line where site differs.
-- OUTER APPLY justified: ranking requires ID.inventsiteid from outer scope —
-- no set-based alternative exists.
OUTER APPLY (
    SELECT TOP 1 *
    FROM WH_Transform.dbo.tbl_DIM_StandardCost dsc2_inner
    WHERE dsc2_inner.Product_ID = cit.itemid
        AND dsc2_inner.CMPNY    = cit.dataareaid
        AND dsc2_inner.siteid  != ID.inventsiteid
        AND ROUND(IIP.PricePerUnit,2,1) BETWEEN (ROUND(dsc2_inner.TotalCost,2,1) - 0.01)
                                             AND (ROUND(dsc2_inner.TotalCost,2,1) + 0.01)
        AND cit.createddatetime BETWEEN dsc2_inner.ActivationDate --RecordEffectiveStartDate
                                   AND dsc2_inner.EndDate --RecordEffectiveEndDate
    ORDER BY dsc2_inner.SiteID  -- deterministic; swap for a business-preferred site if needed
) dsc2



LEFT JOIN WH_Transform.dbo.tbl_DIM_MarketSegmentation dmsc
	ON cij.orderaccount = dmsc.CustomerID
		AND cit.itemid = dmsc.ProductID
		AND cit.dataareaid = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_SalesOrder dso
	ON cit.salesid = dso.SalesOrderId
		AND cit.dataareaid = dso.CMPNY
		AND dso.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Address da
	ON cit.deliverypostaladdress = da.AddressRecID
		AND da.RecordStatus=1 -- was dso.RecordStatus=1: the filter belongs to the address dimension (2026-11-13)

-- =========================== ADDED: invoice dimension key =====================================
LEFT JOIN WH_Transform.dbo.tbl_DIM_Invoice dinv
	ON cit.dataareaid = dinv.CMPNY
		AND cit.invoiceid = dinv.Invoice_ID
		AND cit.invoicedate = dinv.InvoiceDate
		AND isnull(case when cit.salesid = '' then null else cit.salesid end,'none') = dinv.Sales_ID   -- a blank counts as NULL. The D365 link can store a blank as '' instead of NULL.
		AND dinv.RecordStatus=1

-- =========================== ADDED: Salestable Customer CustomerAccount EmployeeKey =====================
LEFT JOIN WH_Raw.dbo.salestable ST
    ON CIT.SALESID = ST.SALESID
        AND CIT.DATAAREAID = ST.DATAAREAID

LEFT JOIN WH_Raw.dbo.CustTable CT
	ON ST.custaccount = CT.accountnum
		AND ST.dataareaid = CT.dataareaid

LEFT JOIN WH_Raw.dbo.hcmworker HCM
	ON ST.workersalesresponsible = HCM.recid

LEFT JOIN WH_Raw.dbo.hcmworker HCMct
	ON CT.maincontactworker = HCMct.recid

LEFT JOIN WH_Transform.dbo.tbl_DIM_Employee dect
	ON coalesce(HCMct.personnelnumber, HCM.personnelnumber) = dect.Personnel_Number
		AND dect.RecordStatus=1

-- =========================== ADDED: exchange-rate joins (currency conversion) ===========================
-- TXN-BASIS joins: fromcurrencycode = cit.currencycode (transaction/document currency).
-- Shared by InvoiceAmount, LineAmount, SalesPrice, Freight, Fuel_Charge, Comms, PLT_Brk_Ch, Tariff_SC, SumMarkup, SumTax, SalesBalance.
LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnUSD
    ON erTxnUSD.fromcurrencycode = cit.currencycode
   AND erTxnUSD.tocurrencycode   = 'USD'
   AND convert(date, convert(char(8), cit.invoicedate, 112)) between erTxnUSD.validfrom and erTxnUSD.validto
   AND erTxnUSD.exchangeratetype = 'Default global rate'
LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
    ON erTxnEUR.fromcurrencycode = cit.currencycode
   AND erTxnEUR.tocurrencycode   = 'EUR'
   AND convert(date, convert(char(8), cit.invoicedate, 112)) between erTxnEUR.validfrom and erTxnEUR.validto
   AND erTxnEUR.exchangeratetype = 'Default global rate'
LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
    ON erTxnCNY.fromcurrencycode = cit.currencycode
   AND erTxnCNY.tocurrencycode   = 'CNY'
   AND convert(date, convert(char(8), cit.invoicedate, 112)) between erTxnCNY.validfrom and erTxnCNY.validto
   AND erTxnCNY.exchangeratetype = 'Default global rate'

-- COST/MST-BASIS joins: fromcurrencycode = dle.accountingcurrency (legal-entity accounting ccy).
-- Shared by CostAmount and CostAmountPhysical (InventTrans AmountMST). Same invoicedate.
LEFT JOIN WH_Raw.dbo.vwExchangeRate erCostUSD
    ON erCostUSD.fromcurrencycode = dle.accountingcurrency
   AND erCostUSD.tocurrencycode   = 'USD'
   AND convert(date, convert(char(8), cit.invoicedate, 112)) between erCostUSD.validfrom and erCostUSD.validto
   AND erCostUSD.exchangeratetype = 'Default global rate'
LEFT JOIN WH_Raw.dbo.vwExchangeRate erCostEUR
    ON erCostEUR.fromcurrencycode = dle.accountingcurrency
   AND erCostEUR.tocurrencycode   = 'EUR'
   AND convert(date, convert(char(8), cit.invoicedate, 112)) between erCostEUR.validfrom and erCostEUR.validto
   AND erCostEUR.exchangeratetype = 'Default global rate'
LEFT JOIN WH_Raw.dbo.vwExchangeRate erCostCNY
    ON erCostCNY.fromcurrencycode = dle.accountingcurrency
   AND erCostCNY.tocurrencycode   = 'CNY'
   AND convert(date, convert(char(8), cit.invoicedate, 112)) between erCostCNY.validfrom and erCostCNY.validto
   AND erCostCNY.exchangeratetype = 'Default global rate'
-- ========================================================================================================
