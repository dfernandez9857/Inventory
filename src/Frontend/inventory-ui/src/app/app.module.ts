import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';

import { AppRoutingModule } from './app-routing.module';
import { AppComponent } from './app.component';
import { MovementListComponent } from './pages/movements/movement-list/movement-list.component';
import { MovementFormComponent } from './pages/movements/movement-form/movement-form.component';
import { StockListComponent } from './pages/stock/stock-list/stock-list.component';
import { MovementFilterComponent } from './pages/movements/movement-filter/movement-filter.component';
import { StockFilterComponent } from './pages/stock/stock-filter/stock-filter.component';
import { HttpClientModule } from '@angular/common/http';
import { FormsModule, ReactiveFormsModule } from '@angular/forms';
import { LoadingComponent } from './shared/components/loading/loading.component';
import { PaginationComponent } from './shared/components/pagination/pagination.component';
import { MessagesComponent } from './shared/components/messages/messages.component';

@NgModule({
  declarations: [
    AppComponent,
    MovementListComponent,
    MovementFormComponent,
    StockListComponent,
    MovementFilterComponent,
    StockFilterComponent,
    LoadingComponent,
    PaginationComponent,
    MessagesComponent
  ],
  imports: [
    BrowserModule,
    AppRoutingModule,
    HttpClientModule,
    FormsModule,
    ReactiveFormsModule
  ],
  providers: [],
  bootstrap: [AppComponent]
})
export class AppModule { }
