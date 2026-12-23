import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { finalize } from 'rxjs';
import { MovementService } from '../../../core/services/movement.service';
import { MovementTypeService } from '../../../core/services/movement-type.service';
import { Movement, MovementFilter, MovementKey } from '../../../models/movement.model';
import { MovementType } from '../../../models/movement-type.model';
import { PagedResult } from '../../../models/paged-result.model';
import { MessageType } from '../../../shared/components/messages/messages.component';

@Component({
  selector: 'app-movement-list',
  templateUrl: './movement-list.component.html',
  styleUrl: './movement-list.component.scss'
})
export class MovementListComponent implements OnInit {
  items: Movement[] = [];
  movementTypes: MovementType[] = [];
  filter: MovementFilter = {
    startDate: null,
    endDate: null,
    movementType: '',
    documentNumber: '',
    pageNumber: 1,
    pageSize: 10
  };
  totalRecords = 0;
  totalPages = 0;
  loading = false;
  message: string | null = null;
  messageType: MessageType = 'info';

  constructor(
    private readonly movementService: MovementService,
    private readonly movementTypeService: MovementTypeService,
    private readonly router: Router,
    private readonly route: ActivatedRoute
  ) {}

  ngOnInit(): void {
    const success = this.route.snapshot.queryParamMap.get('success');
    if (success) {
      this.showMessage(success, 'success');
    }

    this.loadMovementTypes();
    this.load();
  }

  loadMovementTypes(): void {
    this.movementTypeService.getAllAsync().subscribe({
      next: (types) => (this.movementTypes = types),
      error: () => {
        this.movementTypes = [];
      }
    });
  }

  load(): void {
    this.loading = true;
    this.clearMessage();

    this.movementService.getAllAsync(this.filter)
      .pipe(finalize(() => (this.loading = false)))
      .subscribe({
        next: (result: PagedResult<Movement>) => {
          this.items = result.items;
          this.totalRecords = result.totalRecords;
          this.totalPages = result.totalPages;
          this.filter.pageNumber = result.pageNumber;
          this.filter.pageSize = result.pageSize;
        },
        error: () => {
          this.items = [];
          this.totalRecords = 0;
          this.totalPages = 0;
          this.showMessage('No se pudieron cargar los movimientos. Verifique la conexión con la API.', 'danger');
        }
      });
  }

  search(): void {
    this.filter.pageNumber = 1;
    this.load();
  }

  clear(): void {
    this.filter = {
      startDate: null,
      endDate: null,
      movementType: '',
      documentNumber: '',
      pageNumber: 1,
      pageSize: this.filter.pageSize ?? 10
    };
    this.load();
  }

  onPageChange(page: number): void {
    this.filter.pageNumber = page;
    this.load();
  }

  create(): void {
    this.router.navigate(['/movements/new']);
  }

  edit(item: Movement): void {
    this.router.navigate(['/movements/edit'], { queryParams: this.toKey(item) });
  }

  delete(item: Movement): void {
    const label = `${item.documentType}-${item.documentNumber} / ${item.itemCode}`;
    const confirmed = window.confirm(`¿Desea eliminar el movimiento ${label}?`);
    if (!confirmed) {
      return;
    }

    this.loading = true;
    this.clearMessage();
    this.movementService.deleteAsync(this.toKey(item))
      .pipe(finalize(() => (this.loading = false)))
      .subscribe({
        next: () => {
          this.showMessage('Movimiento eliminado correctamente.', 'success');
          this.load();
        },
        error: () => {
          this.showMessage('No se pudo eliminar el movimiento.', 'danger');
        }
      });
  }

  getMovementTypeName(code: string): string {
    const match = this.movementTypes.find((t) => t.code === code);
    return match ? `${match.code} - ${match.name}` : code;
  }

  private toKey(item: Movement): MovementKey {
    return {
      companyCode: item.companyCode,
      salesCompanyCode: item.salesCompanyCode,
      salesWarehouseCode: item.salesWarehouseCode,
      movementType: item.movementType,
      documentType: item.documentType,
      documentNumber: item.documentNumber,
      itemCode: item.itemCode
    };
  }

  private showMessage(message: string, type: MessageType): void {
    this.message = message;
    this.messageType = type;
  }

  private clearMessage(): void {
    this.message = null;
  }
}
