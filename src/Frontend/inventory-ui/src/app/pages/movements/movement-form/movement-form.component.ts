import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { finalize } from 'rxjs';
import { MovementService } from '../../../core/services/movement.service';
import { MovementTypeService } from '../../../core/services/movement-type.service';
import { CreateMovement, Movement, MovementKey, UpdateMovement } from '../../../models/movement.model';
import { MovementType } from '../../../models/movement-type.model';
import { MessageType } from '../../../shared/components/messages/messages.component';

@Component({
  selector: 'app-movement-form',
  templateUrl: './movement-form.component.html',
  styleUrl: './movement-form.component.scss'
})
export class MovementFormComponent implements OnInit {
  form: FormGroup;
  movementTypes: MovementType[] = [];
  isEditMode = false;
  loading = false;
  saving = false;
  message: string | null = null;
  messageType: MessageType = 'info';
  private movementKey: MovementKey | null = null;

  constructor(
    private readonly fb: FormBuilder,
    private readonly movementService: MovementService,
    private readonly movementTypeService: MovementTypeService,
    private readonly route: ActivatedRoute,
    private readonly router: Router
  ) {
    this.form = this.fb.group({
      companyCode: ['', [Validators.required, Validators.maxLength(10)]],
      salesCompanyCode: ['', [Validators.required, Validators.maxLength(10)]],
      salesWarehouseCode: ['', [Validators.required, Validators.maxLength(20)]],
      movementType: ['', [Validators.required, Validators.maxLength(20)]],
      documentType: ['', [Validators.required, Validators.maxLength(20)]],
      documentNumber: ['', [Validators.required, Validators.maxLength(50)]],
      itemCode: ['', [Validators.required, Validators.maxLength(50)]],
      supplier: [''],
      destinationWarehouse: [''],
      quantity: [null, [Validators.required, Validators.min(1)]],
      transactionDate: [this.today(), [Validators.required]],
      referenceDocument1: [''],
      referenceDocument2: [''],
      referenceDocument3: [''],
      referenceDocument4: [''],
      referenceDocument5: ['']
    });
  }

  ngOnInit(): void {
    this.loadMovementTypes();

    const key = this.readKeyFromQuery();
    if (key) {
      this.isEditMode = true;
      this.movementKey = key;
      this.setKeyDisabled(true);
      this.loadMovement(key);
    }
  }

  loadMovementTypes(): void {
    this.movementTypeService.getAllAsync().subscribe({
      next: (types) => (this.movementTypes = types),
      error: () => {
        this.movementTypes = [];
        this.showMessage('No se pudieron cargar los tipos de movimiento.', 'warning');
      }
    });
  }

  loadMovement(key: MovementKey): void {
    this.loading = true;
    this.movementService.getByKeyAsync(key)
      .pipe(finalize(() => (this.loading = false)))
      .subscribe({
        next: (movement: Movement) => this.patchForm(movement),
        error: () => {
          this.showMessage('No se pudo cargar el movimiento solicitado.', 'danger');
        }
      });
  }

  save(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      this.showMessage('Complete los campos obligatorios antes de guardar.', 'warning');
      return;
    }

    const value = this.form.getRawValue();
    const details = {
      supplier: this.emptyToNull(value.supplier),
      destinationWarehouse: this.emptyToNull(value.destinationWarehouse),
      quantity: value.quantity !== null && value.quantity !== '' ? Number(value.quantity) : null,
      transactionDate: value.transactionDate ? value.transactionDate : null,
      referenceDocument1: this.emptyToNull(value.referenceDocument1),
      referenceDocument2: this.emptyToNull(value.referenceDocument2),
      referenceDocument3: this.emptyToNull(value.referenceDocument3),
      referenceDocument4: this.emptyToNull(value.referenceDocument4),
      referenceDocument5: this.emptyToNull(value.referenceDocument5)
    };

    this.saving = true;
    this.message = null;

    const onSuccess = (): void => {
      const success = this.isEditMode
        ? 'Movimiento actualizado correctamente.'
        : 'Movimiento creado correctamente.';
      this.router.navigate(['/movements'], { queryParams: { success } });
    };

    const onError = (err: any): void => {
      const error = `${err?.error?.detail ?? err?.message ?? 'Error desconocido.'}`;
      this.showMessage(`No se pudo guardar el movimiento. ${error}`, 'danger');
    };

    if (this.isEditMode && this.movementKey) {
      const payload: UpdateMovement = details;
      this.movementService.updateAsync(this.movementKey, payload)
        .pipe(finalize(() => (this.saving = false)))
        .subscribe({ next: () => onSuccess(), error: onError });
    } else {
      const payload: CreateMovement = {
        companyCode: value.companyCode,
        salesCompanyCode: value.salesCompanyCode,
        salesWarehouseCode: value.salesWarehouseCode,
        movementType: value.movementType,
        documentType: value.documentType,
        documentNumber: value.documentNumber,
        itemCode: value.itemCode,
        ...details
      };
      this.movementService.createAsync(payload)
        .pipe(finalize(() => (this.saving = false)))
        .subscribe({ next: () => onSuccess(), error: onError });
    }
  }

  cancel(): void {
    this.router.navigate(['/movements']);
  }

  showError(controlName: string): boolean {
    const control = this.form.get(controlName);
    return !!control && control.invalid && (control.dirty || control.touched);
  }

  private patchForm(movement: Movement): void {
    this.form.patchValue({
      companyCode: movement.companyCode,
      salesCompanyCode: movement.salesCompanyCode,
      salesWarehouseCode: movement.salesWarehouseCode,
      movementType: movement.movementType,
      documentType: movement.documentType,
      documentNumber: movement.documentNumber,
      itemCode: movement.itemCode,
      supplier: movement.supplier ?? '',
      destinationWarehouse: movement.destinationWarehouse ?? '',
      quantity: movement.quantity ?? null,
      transactionDate: this.toDateInput(movement.transactionDate),
      referenceDocument1: movement.referenceDocument1 ?? '',
      referenceDocument2: movement.referenceDocument2 ?? '',
      referenceDocument3: movement.referenceDocument3 ?? '',
      referenceDocument4: movement.referenceDocument4 ?? '',
      referenceDocument5: movement.referenceDocument5 ?? ''
    });
  }

  private readKeyFromQuery(): MovementKey | null {
    const params = this.route.snapshot.queryParamMap;
    const companyCode = params.get('companyCode');
    const salesCompanyCode = params.get('salesCompanyCode');
    const salesWarehouseCode = params.get('salesWarehouseCode');
    const movementType = params.get('movementType');
    const documentType = params.get('documentType');
    const documentNumber = params.get('documentNumber');
    const itemCode = params.get('itemCode');

    if (
      companyCode && salesCompanyCode && salesWarehouseCode &&
      movementType && documentType && documentNumber && itemCode
    ) {
      return {
        companyCode,
        salesCompanyCode,
        salesWarehouseCode,
        movementType,
        documentType,
        documentNumber,
        itemCode
      };
    }

    return null;
  }

  private setKeyDisabled(disabled: boolean): void {
    const keyFields = [
      'companyCode',
      'salesCompanyCode',
      'salesWarehouseCode',
      'movementType',
      'documentType',
      'documentNumber',
      'itemCode'
    ];

    keyFields.forEach((field) => {
      const control = this.form.get(field);
      if (!control) {
        return;
      }
      if (disabled) {
        control.disable();
      } else {
        control.enable();
      }
    });
  }

  private toDateInput(value?: string | null): string {
    if (!value) {
      return '';
    }
    return value.substring(0, 10);
  }

  private today(): string {
    return new Date().toISOString().substring(0, 10);
  }

  private emptyToNull(value: string | null | undefined): string | null {
    if (value === undefined || value === null) {
      return null;
    }
    const trimmed = value.toString().trim();
    return trimmed === '' ? null : trimmed;
  }

  private showMessage(message: string, type: MessageType): void {
    this.message = message;
    this.messageType = type;
  }
}
