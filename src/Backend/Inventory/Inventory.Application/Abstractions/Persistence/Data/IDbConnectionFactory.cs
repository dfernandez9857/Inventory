using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Inventory.Application.Abstractions.Persistence.Data
{
    public interface IDbConnectionFactory
    {
        IDbConnection CreateConnection();
    }
}
