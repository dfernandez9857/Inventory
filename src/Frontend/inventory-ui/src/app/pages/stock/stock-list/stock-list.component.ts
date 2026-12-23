import { Component, OnInit } from '@angular/core';
import { finalize } from 'rxjs';
import { StockService } from '../../../core/services/stock.service';
import { PagedResult } from '../../../models/paged-result.model';
import { Stock, StockFilter } from '../../../models/stock.model';

@Component({
  selector: 'app-stock-list',
  templateUrl: './stock-list.component.html',
  styleUrl: './stock-list.component.scss'
})
export class StockListComponent implements OnInit {
  items: Stock[] = [];
  filter: StockFilter = {
    companyCode: '',
    salesCompanyCode: '',
    warehouseCode: '',
    itemCode: '',
    pageNumber: 1,
    pageSize: 10
  };
  totalRecords = 0;
  totalPages = 0;
  loading = false;
  errorMessage: string | null = null;

  constructor(private readonly stockService: StockService) {}

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading = true;
    this.errorMessage = null;

    this.stockService.getAllAsync(this.filter)
      .pipe(finalize(() => (this.loading = false)))
      .subscribe({
        next: (result: PagedResult<Stock>) => {
          this.items = result.items;
          this.totalRecords = result.totalRecords;
          this.totalPages = result.totalPages;
          this.filter.pageNumber = result.pageNumber;
          this.filter.pageSize = result.pageSize;
        },
        error: () => {
          this.errorMessage = 'No se pudo cargar el stock. Verifique la conexión con la API.';
          this.items = [];
          this.totalRecords = 0;
          this.totalPages = 0;
        }
      });
  }

  search(): void {
    this.filter.pageNumber = 1;
    this.load();
  }

  clear(): void {
    this.filter = {
      companyCode: '',
      salesCompanyCode: '',
      warehouseCode: '',
      itemCode: '',
      pageNumber: 1,
      pageSize: this.filter.pageSize ?? 10
    };
    this.load();
  }

  onPageChange(page: number): void {
    this.filter.pageNumber = page;
    this.load();
  }
}
