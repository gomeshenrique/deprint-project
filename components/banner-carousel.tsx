import Image from "next/image";
import { SwiperCarousel } from "@/components/ui/swiper-carousel";

const banners = [
  {
    src: "/banner_1.png",
    alt: "Enviamos para todo o Brasil. Seja um revendedor Deprint. WhatsApp 21 97294-4994",
  },
  {
    src: "/banner_2.png",
    alt: "Adesivos, banners e lonas com produção em 24 horas. Deprint",
  },
  {
    src: "/banner_3.png",
    alt: "Alunos e professores: imprima seu material didático com a Deprint. Produção em 24 horas",
  },
] as const;

export function BannerCarousel() {
  return (
    <div className="relative w-full overflow-hidden mt-16 lg:mt-20">
      <SwiperCarousel loop={banners.length > 1}>
        {banners.map((banner, index) => (
          <div
            key={banner.src}
            className="relative w-full h-[320px] flex items-center justify-center"
          >
            <Image
              src={banner.src}
              alt={banner.alt}
              width={1440}
              height={320}
              className="object-contain max-w-full max-h-full"
              priority={index === 0}
              sizes="100vw"
            />
          </div>
        ))}
      </SwiperCarousel>
    </div>
  );
}
