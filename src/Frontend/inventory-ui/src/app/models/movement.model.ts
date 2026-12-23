export interface MovementKey {
  companyCode: string;
  salesCompanyCode: string;
  salesWarehouseCode: string;
  movementType: string;
  documentType: string;
  documentNumber: string;
  itemCode: string;
}

export interface MovementDetails {
  supplier?: string | null;
  destinationWarehouse?: string | null;
  quantity?: number | null;
  transactionDate?: string | null;
  referenceDocument1?: string | null;
  referenceDocument2?: string | null;
  referenceDocument3?: string | null;
  referenceDocument4?: string | null;
  referenceDocument5?: string | null;
}

export interface Movement extends MovementKey, MovementDetails {
  key?: MovementKey;
}

export interface CreateMovement {
  companyCode: string;
  salesCompanyCode: string;
  salesWarehouseCode: string;
  movementType: string;
  documentType: string;
  documentNumber: string;
  itemCode: string;
  supplier?: string | null;
  destinationWarehouse?: string | null;
  quantity?: number | null;
  transactionDate?: string | null;
  referenceDocument1?: string | null;
  referenceDocument2?: string | null;
  referenceDocument3?: string | null;
  referenceDocument4?: string | null;
  referenceDocument5?: string | null;
}

export interface UpdateMovement {
  supplier?: string | null;
  destinationWarehouse?: string | null;
  quantity?: number | null;
  transactionDate?: string | null;
  referenceDocument1?: string | null;
  referenceDocument2?: string | null;
  referenceDocument3?: string | null;
  referenceDocument4?: string | null;
  referenceDocument5?: string | null;
}

export interface MovementFilter {
  startDate?: string | null;
  endDate?: string | null;
  movementType?: string | null;
  documentNumber?: string | null;
  pageNumber?: number;
  pageSize?: number;
}
