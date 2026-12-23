import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { environment } from '../../../environments/environment';
import { Observable } from 'rxjs';
import { MovementType } from '../../models/movement-type.model';

@Injectable({
  providedIn: 'root'
})
export class MovementTypeService {

  private readonly apiURL : string = `${environment.apiURL}/api/movement-types`

  constructor(private http:  HttpClient) { }

  getAllAsync() : Observable<MovementType[]>{
    return this.http.get<MovementType[]>(this.apiURL);
  }

}
