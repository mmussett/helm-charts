# MySQL Helm Chart

This Helm chart deploys MySQL 8.4.2 on Kubernetes with persistent storage in the `tibco` namespace.

## Prerequisites

- Kubernetes cluster (tested on Minikube)
- Helm 3.x installed
- kubectl configured to access your cluster

## Chart Structure

```
mysql-chart/
├── Chart.yaml              # Chart metadata and version info
├── values.yaml             # Default configuration values
└── templates/
    ├── _helpers.tpl        # Template helper functions
    ├── namespace.yaml      # Namespace definition
    ├── secret.yaml         # MySQL root password secret
    ├── service.yaml        # MySQL service
    ├── deployment.yaml     # MySQL deployment
    ├── pvc.yaml           # PersistentVolumeClaim
    └── pv.yaml            # PersistentVolume
```

## Installation

### Basic Installation

To install the chart with the release name `mysql-release`:

```bash
helm install mysql-release ./mysql-chart
```

### Custom Installation

Override default values during installation:

```bash
helm install mysql-release ./mysql-chart \
  --set mysql.rootPassword="your-secure-password" \
  --set namespace.name="your-namespace" \
  --set persistence.size="20Gi"
```

### Installation with Custom Values File

Create a custom values file (e.g., `custom-values.yaml`):

```yaml
namespace:
  name: production
  
mysql:
  rootPassword: "my-secure-password"
  
persistence:
  size: 20Gi
  
resources:
  requests:
    memory: "1Gi"
    cpu: "1000m"
  limits:
    memory: "2Gi"
    cpu: "2000m"
```

Install with custom values:

```bash
helm install mysql-release ./mysql-chart -f custom-values.yaml
```

## Testing the Chart

Before installing the chart, it's recommended to test and validate it.

### Lint the Chart

Check for potential issues or errors in the chart:

```bash
helm lint ./mysql-chart
```

### Dry Run Installation

Preview what resources will be created without actually installing:

```bash
helm install mysql-release ./mysql-chart --dry-run --debug
```

This will:
- Validate the chart syntax
- Render all templates with the provided values
- Display the resulting Kubernetes manifests
- Show any errors without creating resources

### Template Rendering

Render templates locally to inspect the generated manifests:

```bash
# Render all templates
helm template mysql-release ./mysql-chart

# Render with custom values
helm template mysql-release ./mysql-chart \
  --set mysql.rootPassword="test-password" \
  --set namespace.name="testing"

# Save rendered output to a file for review
helm template mysql-release ./mysql-chart > rendered-manifests.yaml
```

### Test Installation

Install the chart in a test namespace:

```bash
# Create a test namespace
kubectl create namespace mysql-test

# Install with test values
helm install mysql-test ./mysql-chart \
  --namespace mysql-test \
  --set namespace.name="mysql-test" \
  --set namespace.create=false

# Verify the installation
kubectl get all,pvc,secret -n mysql-test

# Test MySQL connectivity
kubectl exec -it -n mysql-test deployment/mysql-test-mysql -- mysql -u root -ptibco123! -e "SELECT VERSION();"

# Clean up test installation
helm uninstall mysql-test
kubectl delete namespace mysql-test
```

### Validate Kubernetes Resources

After rendering templates, validate them against Kubernetes schemas:

```bash
# Render and validate using kubectl
helm template mysql-release ./mysql-chart | kubectl apply --dry-run=client -f -
```

## Configuration

### Key Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `namespace.name` | Kubernetes namespace | `tibco` |
| `namespace.create` | Create namespace if it doesn't exist | `true` |
| `image.repository` | MySQL Docker image repository | `mysql` |
| `image.tag` | MySQL version | `8.4.2` |
| `mysql.rootPassword` | MySQL root password | `tibco123!` |
| `service.port` | MySQL service port | `3306` |
| `persistence.enabled` | Enable persistent storage | `true` |
| `persistence.size` | Storage size | `10Gi` |
| `persistence.storageClassName` | Storage class name | `standard` |
| `persistence.hostPath` | Host path for PV | `/mnt/data/mysql` |
| `resources.requests.memory` | Memory request | `512Mi` |
| `resources.requests.cpu` | CPU request | `500m` |
| `resources.limits.memory` | Memory limit | `1Gi` |
| `resources.limits.cpu` | CPU limit | `1000m` |

## Verification

Check the deployment status:

```bash
# List Helm releases
helm list

# Check pod status
kubectl get pods -n tibco

# Check service
kubectl get svc -n tibco

# Check persistent volume claim
kubectl get pvc -n tibco

# Check persistent volume
kubectl get pv
```

View MySQL logs:

```bash
kubectl logs -n tibco deployment/mysql-release-mysql
```

## Accessing MySQL

### From Within the Cluster

```bash
# Get a shell in the MySQL pod
kubectl exec -it -n tibco deployment/mysql-release-mysql -- bash

# Connect to MySQL
mysql -u root -p
# Enter password: tibco123! (or your custom password)
```

### Port Forward for Local Access

```bash
kubectl port-forward -n tibco svc/mysql-release-mysql 3306:3306
```

Then connect from your local machine:

```bash
mysql -h 127.0.0.1 -u root -p
```

## Upgrading

Update configuration values and upgrade the release:

```bash
helm upgrade mysql-release ./mysql-chart \
  --set mysql.rootPassword="new-password"
```

Upgrade with a custom values file:

```bash
helm upgrade mysql-release ./mysql-chart -f custom-values.yaml
```

## Undeployment

### Standard Uninstall

Remove the Helm release:

```bash
helm uninstall mysql-release
```

This will delete:
- Deployment
- Service
- Secret
- PersistentVolumeClaim

### Complete Cleanup

For complete removal including persistent data:

```bash
# Uninstall the Helm release
helm uninstall mysql-release

# Delete the PersistentVolume (if needed)
kubectl delete pv mysql-release-mysql-pv

# Delete the namespace (if you want to remove it)
kubectl delete namespace tibco
```

**Warning:** Deleting the PersistentVolume will result in data loss. The PV has a `Retain` reclaim policy, so it won't be automatically deleted when the PVC is removed.

### Verify Cleanup

```bash
# Verify Helm release is removed
helm list

# Check for remaining resources
kubectl get all -n tibco
kubectl get pvc -n tibco
kubectl get pv | grep mysql
```

## Troubleshooting

### Pod Won't Start

Check pod events:
```bash
kubectl describe pod -n tibco -l app=mysql
```

### Storage Issues

Check PVC status:
```bash
kubectl describe pvc -n tibco mysql-release-mysql-pvc
```

Check PV status:
```bash
kubectl describe pv mysql-release-mysql-pv
```

### Connection Issues

Verify service endpoints:
```bash
kubectl get endpoints -n tibco mysql-release-mysql
```

### View All Resources

```bash
kubectl get all,pvc,secret -n tibco
```

## Backup and Restore

### Backup MySQL Data

```bash
# Create a backup
kubectl exec -n tibco deployment/mysql-release-mysql -- \
  mysqldump -u root -ptibco123! --all-databases > backup.sql
```

### Restore MySQL Data

```bash
# Restore from backup
kubectl exec -i -n tibco deployment/mysql-release-mysql -- \
  mysql -u root -ptibco123! < backup.sql
```

## Security Considerations

1. **Change Default Password**: Always change the default root password in production
2. **Use Kubernetes Secrets**: The password is stored as a base64-encoded Secret
3. **Limit Access**: Use NetworkPolicies to restrict access to MySQL
4. **Regular Updates**: Keep MySQL version updated for security patches

## Notes

- The chart uses a `hostPath` PersistentVolume, which is suitable for development/testing (especially Minikube)
- For production environments, consider using a proper storage provisioner (NFS, cloud storage, etc.)
- The service uses `clusterIP: None` (headless service) for direct pod access
- The deployment strategy is set to `Recreate` to avoid multiple pods accessing the same volume

## Support

For issues or questions:
- Check the Kubernetes events: `kubectl get events -n tibco --sort-by='.lastTimestamp'`
- Review pod logs: `kubectl logs -n tibco -l app=mysql`
- Verify Helm chart: `helm lint ./mysql-chart`
