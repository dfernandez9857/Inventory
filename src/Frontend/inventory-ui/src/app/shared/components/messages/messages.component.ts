import { Component, EventEmitter, Input, Output } from '@angular/core';

export type MessageType = 'success' | 'danger' | 'warning' | 'info';

@Component({
  selector: 'app-messages',
  templateUrl: './messages.component.html',
  styleUrl: './messages.component.scss'
})
export class MessagesComponent {
  @Input() type: MessageType = 'info';
  @Input() message: string | null = null;
  @Input() dismissible = true;

  @Output() closed = new EventEmitter<void>();

  onClose(): void {
    this.message = null;
    this.closed.emit();
  }
}
