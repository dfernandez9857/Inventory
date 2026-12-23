export interface Stock {
  companyCode: string;
  salesCompanyCode: string;
  warehouseCode: string;
  itemCode: string;
  currentStock: number;
}

export interface StockFilter {
  companyCode?: string;
  salesCompanyCode?: string;
  warehouseCode?: string;
  itemCode?: string;
  pageNumber?: number;
  pageSize?: number;
}
