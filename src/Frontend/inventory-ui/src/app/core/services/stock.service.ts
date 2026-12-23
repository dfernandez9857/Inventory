import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PagedResult } from '../../models/paged-result.model';
import { Stock, StockFilter } from '../../models/stock.model';
import { HttpParamsHelper } from '../helpers/http-params.helper';

@Injectable({
  providedIn: 'root'
})
export class StockService {

  private readonly apiURL: string = `${environment.apiURL}/api/stocks`;

  constructor(private http: HttpClient) { }

  getAllAsync(filter?: StockFilter): Observable<PagedResult<Stock>> {
    return this.http.get<PagedResult<Stock>>(this.apiURL, {
      params: HttpParamsHelper.build(filter)
    });
  }
}
