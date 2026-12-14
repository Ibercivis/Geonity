import { Link } from 'react-router-dom'
import { useState } from 'react'
import { Building2 } from '@/components/main/icons'
import { mediaUrl } from '@/lib/utils'
import { orgDescriptionText, orgName } from '@/api/orgExplore'
import type { Organization } from '@/types'
export function FeaturedOrgCard({ org }: { org: Organization }) {
  const [coverFailed, setCoverFailed] = useState(false),
    [logoFailed, setLogoFailed] = useState(false)
  const description = orgDescriptionText(org)
  return (
    <Link to={`/organizations/${org.id}`} className="main-org-featured">
      <div className="main-org-featured-cover">
        {org.cover && !coverFailed && (
          <img
            src={mediaUrl(org.cover)}
            alt=""
            loading="lazy"
            onError={() => setCoverFailed(true)}
          />
        )}
      </div>
      <div className="main-org-featured-body">
        <div className="main-org-logo">
          {org.logo && !logoFailed ? (
            <img
              src={mediaUrl(org.logo)}
              alt=""
              loading="lazy"
              onError={() => setLogoFailed(true)}
            />
          ) : (
            <Building2 aria-hidden />
          )}
        </div>
        <div className="main-org-featured-copy">
          <h3 className="line-clamp-2">{orgName(org)}</h3>
          {description && <p className="line-clamp-3">{description}</p>}
        </div>
      </div>
    </Link>
  )
}
