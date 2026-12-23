import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { MovementListComponent } from './pages/movements/movement-list/movement-list.component';
import { MovementFormComponent } from './pages/movements/movement-form/movement-form.component';
import { StockListComponent } from './pages/stock/stock-list/stock-list.component';

const routes: Routes = [
  { path: '', redirectTo: 'movements', pathMatch: 'full' },
  { path: 'movements', component: MovementListComponent },
  { path: 'movements/new', component: MovementFormComponent },
  { path: 'movements/edit', component: MovementFormComponent },
  { path: 'stock', component: StockListComponent },
  { path: '**', redirectTo: 'movements' }
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }
