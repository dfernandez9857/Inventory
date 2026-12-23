import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';

import { MovementFilterComponent } from './movement-filter.component';

describe('MovementFilterComponent', () => {
  let component: MovementFilterComponent;
  let fixture: ComponentFixture<MovementFilterComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [MovementFilterComponent],
      imports: [FormsModule]
    }).compileComponents();

    fixture = TestBed.createComponent(MovementFilterComponent);
    component = fixture.componentInstance;
    component.filter = {
      startDate: null,
      endDate: null,
      movementType: '',
      documentNumber: '',
      pageNumber: 1,
      pageSize: 10
    };
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
