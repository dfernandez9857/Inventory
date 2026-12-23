import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';

import { StockFilterComponent } from './stock-filter.component';

describe('StockFilterComponent', () => {
  let component: StockFilterComponent;
  let fixture: ComponentFixture<StockFilterComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [StockFilterComponent],
      imports: [FormsModule]
    }).compileComponents();

    fixture = TestBed.createComponent(StockFilterComponent);
    component = fixture.componentInstance;
    component.filter = {
      companyCode: '',
      salesCompanyCode: '',
      warehouseCode: '',
      itemCode: '',
      pageNumber: 1,
      pageSize: 10
    };
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
