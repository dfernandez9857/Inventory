import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';

import { AppRoutingModule } from './app-routing.module';
import { AppComponent } from './app.component';
import { MovementListComponent } from './pages/movements/movement-list/movement-list.component';
import { MovementFormComponent } from './pages/movements/movement-form/movement-form.component';
import { StockListComponent } from './pages/stock/stock-list/stock-list.component';

@NgModule({
  declarations: [
    AppComponent,
    MovementListComponent,
    MovementFormComponent,
    StockListComponent
  ],
  imports: [
    BrowserModule,
    AppRoutingModule
  ],
  providers: [],
  bootstrap: [AppComponent]
})
export class AppModule { }
