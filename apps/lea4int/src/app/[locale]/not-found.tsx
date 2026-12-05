import Link from 'next/link'
import { useTranslations } from 'next-intl'

import { buttonTypes } from '@/components/button/button'
import { SadSuitcase } from '@/components/illustrations/sad-suitcase.svg'
import { Typography } from '@/components/typography/typography'

// Note that `app/[locale]/[...rest]/page.tsx`
// is necessary for this page to render.

export default function NotFoundPage() {
  const t = useTranslations('not-found-page')

  return (
    <div className='flex min-h-screen flex-col items-center justify-center gap-6 px-6 py-12 text-center'>
      <SadSuitcase className='desktop:w-[440px] w-[280px]' />
      <Typography as='h1' size='heading-xl' color='europe-dark'>
        {t('title')}
      </Typography>
      <Typography as='p' size='body-lg' color='europe' className='max-w-[520px]'>
        {t('description')}
      </Typography>
      <Link href='/' className={buttonTypes({ intent: 'primary' })}>
        {t('back-to-home')}
      </Link>
    </div>
  )
}
