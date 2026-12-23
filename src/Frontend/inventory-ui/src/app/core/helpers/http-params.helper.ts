import { HttpParams } from '@angular/common/http';

export class HttpParamsHelper {

  static build(values?: object): HttpParams {
    let params = new HttpParams();

    if (values) {
      Object.entries(values).forEach(([key, value]) => {
        if (value !== undefined && value !== null && value !== '') {
          params = params.set(key, String(value));
        }
      });
    }

    return params;
  }
}