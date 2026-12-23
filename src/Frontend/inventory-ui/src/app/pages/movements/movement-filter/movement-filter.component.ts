import { Component, EventEmitter, Input, Output } from '@angular/core';
import { MovementFilter } from '../../../models/movement.model';
import { MovementType } from '../../../models/movement-type.model';

@Component({
  selector: 'app-movement-filter',
  templateUrl: './movement-filter.component.html',
  styleUrl: './movement-filter.component.scss'
})
export class MovementFilterComponent {
  @Input() filter!: MovementFilter;
  @Input() movementTypes: MovementType[] = [];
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
