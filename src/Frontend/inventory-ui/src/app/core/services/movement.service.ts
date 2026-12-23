import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  CreateMovement,
  Movement,
  MovementFilter,
  MovementKey,
  UpdateMovement
} from '../../models/movement.model';
import { PagedResult } from '../../models/paged-result.model';
import { HttpParamsHelper } from '../helpers/http-params.helper';

@Injectable({
  providedIn: 'root'
})
export class MovementService {

  private readonly apiURL: string = `${environment.apiURL}/api/movements`;
  private readonly byKeyURL: string = `${this.apiURL}/by-key`;

  constructor(private http: HttpClient) { }

  getAllAsync(filter?: MovementFilter): Observable<PagedResult<Movement>> {
    return this.http.get<PagedResult<Movement>>(this.apiURL, {
      params: HttpParamsHelper.build(filter)
    });
  }

  getByKeyAsync(key: MovementKey): Observable<Movement> {
    return this.http.get<Movement>(this.byKeyURL, {
      params: HttpParamsHelper.build(key)
    });
  }

  createAsync(request: CreateMovement): Observable<Movement> {
    return this.http.post<Movement>(this.apiURL, request);
  }

  updateAsync(key: MovementKey, request: UpdateMovement): Observable<void> {
    return this.http.put<void>(this.byKeyURL, request, {
      params: HttpParamsHelper.build(key)
    });
  }

  deleteAsync(key: MovementKey): Observable<void> {
    return this.http.delete<void>(this.byKeyURL, {
      params: HttpParamsHelper.build(key)
    });
  }
}
