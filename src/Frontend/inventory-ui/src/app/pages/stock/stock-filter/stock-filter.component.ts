import { Component, EventEmitter, Input, Output } from '@angular/core';
import { StockFilter } from '../../../models/stock.model';

@Component({
  selector: 'app-stock-filter',
  templateUrl: './stock-filter.component.html',
  styleUrl: './stock-filter.component.scss'
})
export class StockFilterComponent {
  @Input() filter!: StockFilter;
  @Input() loading = false;

  @Output() search = new EventEmitter<void>();
  @Output() clear = new EventEmitter<void>();

  onSearch(): void {
    this.search.emit();
  }

  onClear(): void {
    this.clear.emit();
  }
}
